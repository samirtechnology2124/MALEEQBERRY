import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({this.databasePath});

  final String? databasePath;
  Database? _db;
  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async => openDatabase(
    databasePath ?? p.join(await getDatabasesPath(), 'maleeqberry_v1.db'),
    version: 3,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, reference_number TEXT, unit TEXT NOT NULL, measurement_notes TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE measurements(id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER NOT NULL REFERENCES customers(id) ON DELETE CASCADE, measurement_name TEXT NOT NULL, measurement_value REAL NOT NULL, UNIQUE(customer_id, measurement_name))',
      );
      await db.execute(
        'CREATE TABLE style_notes(id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER REFERENCES customers(id) ON DELETE SET NULL, style_id TEXT, title TEXT NOT NULL, fabric_type TEXT, colour TEXT, instructions TEXT, additional_notes TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE favourites(style_id TEXT PRIMARY KEY, created_at TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE measurement_history(id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER NOT NULL REFERENCES customers(id) ON DELETE CASCADE, unit TEXT NOT NULL, snapshot_json TEXT NOT NULL, saved_at TEXT NOT NULL)',
      );
      await db.execute('CREATE INDEX idx_customers_name ON customers(name)');
      await db.execute('CREATE INDEX idx_notes_title ON style_notes(title)');
      await db.execute(
        'CREATE TABLE app_preferences(preference_key TEXT PRIMARY KEY, preference_value TEXT NOT NULL)',
      );
      await db.insert('app_preferences', {
        'preference_key': 'default_unit',
        'preference_value': 'cm',
      });
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute(
          'ALTER TABLE customers ADD COLUMN measurement_notes TEXT',
        );
        await db.execute(
          'CREATE TABLE measurement_history(id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER NOT NULL REFERENCES customers(id) ON DELETE CASCADE, unit TEXT NOT NULL, snapshot_json TEXT NOT NULL, saved_at TEXT NOT NULL)',
        );
      }
      if (oldVersion < 3) {
        await db.execute(
          'CREATE TABLE app_preferences(preference_key TEXT PRIMARY KEY, preference_value TEXT NOT NULL)',
        );
        await db.insert('app_preferences', {
          'preference_key': 'default_unit',
          'preference_value': 'cm',
        });
      }
    },
  );

  Future<List<Map<String, Object?>>> customers({
    String search = '',
    bool alpha = false,
  }) async {
    final d = await db;
    return d.query(
      'customers',
      where: 'name LIKE ? OR reference_number LIKE ?',
      whereArgs: ['%$search%', '%$search%'],
      orderBy: alpha ? 'name COLLATE NOCASE' : 'updated_at DESC',
    );
  }

  Future<int> saveCustomer({
    int? id,
    required String name,
    String? reference,
    String? measurementNotes,
    required String unit,
    required Map<String, double> measures,
  }) async {
    final d = await db;
    final now = DateTime.now().toIso8601String();
    return d.transaction((txn) async {
      late int key;
      if (id == null) {
        key = await txn.insert('customers', {
          'name': name.trim(),
          'reference_number': reference,
          'measurement_notes': measurementNotes,
          'unit': unit,
          'created_at': now,
          'updated_at': now,
        });
      } else {
        key = id;
        final previous = await txn.query(
          'measurements',
          where: 'customer_id=?',
          whereArgs: [id],
        );
        if (previous.isNotEmpty) {
          final old = {
            for (final row in previous)
              row['measurement_name']: row['measurement_value'],
          };
          final customer = await txn.query(
            'customers',
            columns: ['unit'],
            where: 'id=?',
            whereArgs: [id],
            limit: 1,
          );
          await txn.insert('measurement_history', {
            'customer_id': id,
            'unit': customer.first['unit'],
            'snapshot_json': jsonEncode(old),
            'saved_at': now,
          });
        }
        await txn.update(
          'customers',
          {
            'name': name.trim(),
            'reference_number': reference,
            'measurement_notes': measurementNotes,
            'unit': unit,
            'updated_at': now,
          },
          where: 'id=?',
          whereArgs: [id],
        );
        await txn.delete(
          'measurements',
          where: 'customer_id=?',
          whereArgs: [id],
        );
      }
      for (final entry in measures.entries) {
        await txn.insert('measurements', {
          'customer_id': key,
          'measurement_name': entry.key,
          'measurement_value': entry.value,
        });
      }
      return key;
    });
  }

  Future<Map<String, double>> measurements(int id) async {
    final rows = await (await db).query(
      'measurements',
      where: 'customer_id=?',
      whereArgs: [id],
    );
    return {
      for (final row in rows)
        row['measurement_name'] as String: (row['measurement_value'] as num)
            .toDouble(),
    };
  }

  Future<List<Map<String, Object?>>> measurementHistory(int id) async =>
      (await db).query(
        'measurement_history',
        where: 'customer_id=?',
        whereArgs: [id],
        orderBy: 'saved_at DESC',
      );

  Future<void> deleteCustomer(int id) async =>
      (await db).delete('customers', where: 'id=?', whereArgs: [id]);
  Future<int> customerCount() async =>
      Sqflite.firstIntValue(
        await (await db).rawQuery('SELECT COUNT(*) FROM customers'),
      ) ??
      0;

  Future<List<Map<String, Object?>>> notes({String search = ''}) async =>
      (await db).query(
        'style_notes',
        where: 'title LIKE ? OR fabric_type LIKE ? OR colour LIKE ? OR instructions LIKE ? OR additional_notes LIKE ?',
        whereArgs: [
          '%$search%',
          '%$search%',
          '%$search%',
          '%$search%',
          '%$search%',
        ],
        orderBy: 'updated_at DESC',
      );
  Future<void> saveNote({
    int? id,
    int? customerId,
    String? styleId,
    required String title,
    required String fabric,
    required String colour,
    required String instructions,
    required String extra,
  }) async {
    final d = await db;
    final now = DateTime.now().toIso8601String();
    final row = {
      'customer_id': customerId,
      'style_id': styleId,
      'title': title,
      'fabric_type': fabric,
      'colour': colour,
      'instructions': instructions,
      'additional_notes': extra,
      'updated_at': now,
    };
    if (id == null) {
      await d.insert('style_notes', {...row, 'created_at': now});
    } else {
      await d.update('style_notes', row, where: 'id=?', whereArgs: [id]);
    }
  }

  Future<void> deleteNote(int id) async =>
      (await db).delete('style_notes', where: 'id=?', whereArgs: [id]);
  Future<bool> isFavourite(String id) async => (await (await db).query(
    'favourites',
    where: 'style_id=?',
    whereArgs: [id],
  )).isNotEmpty;
  Future<void> toggleFavourite(String id) async {
    final d = await db;
    if (await isFavourite(id)) {
      await d.delete('favourites', where: 'style_id=?', whereArgs: [id]);
    } else {
      await d.insert('favourites', {
        'style_id': id,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<int> favouriteCount() async =>
      Sqflite.firstIntValue(
        await (await db).rawQuery('SELECT COUNT(*) FROM favourites'),
      ) ??
      0;
  Future<String> defaultUnit() async {
    final rows = await (await db).query(
      'app_preferences',
      columns: ['preference_value'],
      where: 'preference_key=?',
      whereArgs: ['default_unit'],
      limit: 1,
    );
    return rows.isEmpty ? 'cm' : rows.first['preference_value'] as String;
  }

  Future<void> setDefaultUnit(String unit) async {
    if (unit != 'cm' && unit != 'in') throw ArgumentError.value(unit, 'unit');
    await (await db).insert('app_preferences', {
      'preference_key': 'default_unit',
      'preference_value': unit,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteAll() async {
    final d = await db;
    await d.transaction((t) async {
      await t.delete('style_notes');
      await t.delete('favourites');
      await t.delete('customers');
    });
  }

  Future<void> close() async {
    final opened = _db;
    if (opened == null) return;
    await opened.close();
    _db = null;
  }
}
