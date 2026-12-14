import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:maleeqberry/src/data/app_database.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory temp;
  late AppDatabase database;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('maleeqberry-db-test-');
    database = AppDatabase(
      databasePath: '${temp.path}${Platform.pathSeparator}test.db',
    );
  });

  tearDown(() async {
    await database.close();
    await temp.delete(recursive: true);
  });

  test('creates, reads, updates, histories and deletes a profile', () async {
    final id = await database.saveCustomer(
      name: 'Sample fitting label',
      reference: 'REF-1',
      unit: 'cm',
      measures: {'Bust': 92, 'Waist': 72},
    );
    expect((await database.customers()).single['name'], 'Sample fitting label');
    expect(await database.measurements(id), {'Bust': 92.0, 'Waist': 72.0});

    await database.saveCustomer(
      id: id,
      name: 'Sample fitting label',
      reference: 'REF-1',
      unit: 'cm',
      measures: {'Bust': 94},
    );
    expect(await database.measurements(id), {'Bust': 94.0});
    expect((await database.measurementHistory(id)).length, 1);

    await database.saveNote(
      customerId: id,
      styleId: 'wrap_dress',
      title: 'Fitting note',
      fabric: 'Cotton',
      colour: 'Plum',
      instructions: 'Check ease',
      extra: '',
    );
    await database.deleteCustomer(id);
    expect(await database.customers(), isEmpty);
    expect(await database.measurements(id), isEmpty);
    expect((await database.notes()).single['customer_id'], isNull);
  });

  test('stores notes and favourites and data survives reopening', () async {
    await database.saveNote(
      title: 'Lookbook note',
      styleId: 'kaftan',
      fabric: 'Linen',
      colour: 'Ivory',
      instructions: 'Keep the drape relaxed',
      extra: 'Test persistence',
    );
    await database.toggleFavourite('kaftan');
    await database.setDefaultUnit('in');
    await database.close();

    database = AppDatabase(
      databasePath: '${temp.path}${Platform.pathSeparator}test.db',
    );
    expect((await database.notes()).single['title'], 'Lookbook note');
    expect(await database.isFavourite('kaftan'), isTrue);
    expect(await database.defaultUnit(), 'in');
  });

  test('delete all removes user records but keeps app preferences', () async {
    await database.saveCustomer(
      name: 'Local label',
      unit: 'cm',
      measures: {'Hip': 100},
    );
    await database.saveNote(
      title: 'Local note',
      fabric: '',
      colour: '',
      instructions: '',
      extra: '',
    );
    await database.toggleFavourite('an_boubou');
    await database.deleteAll();
    expect(await database.customers(), isEmpty);
    expect(await database.notes(), isEmpty);
    expect(await database.favouriteCount(), 0);
    expect(await database.defaultUnit(), 'cm');
  });

  test('migrates a version 1 database and preserves profiles', () async {
    final path = '${temp.path}${Platform.pathSeparator}test.db';
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, reference_number TEXT, unit TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)',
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
        },
      ),
    );
    final now = DateTime.now().toIso8601String();
    final id = await old.insert('customers', {
      'name': 'Existing local label',
      'unit': 'in',
      'created_at': now,
      'updated_at': now,
    });
    await old.insert('measurements', {
      'customer_id': id,
      'measurement_name': 'Waist',
      'measurement_value': 29.5,
    });
    await old.close();

    expect(await database.measurements(id), {'Waist': 29.5});
    expect(await database.defaultUnit(), 'cm');
  });
}
