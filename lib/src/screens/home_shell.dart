import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/app_database.dart';
import '../services/fabric_estimator.dart';
import '../services/measurement_units.dart';

const measureFields = [
  'Bust',
  'Under bust',
  'Waist',
  'Hip',
  'Shoulder',
  'Shoulder to bust',
  'Bust point',
  'Armhole',
  'Sleeve length',
  'Upper arm',
  'Wrist',
  'Blouse length',
  'Top length',
  'Skirt length',
  'Trouser length',
  'Inside leg',
  'Outside leg',
  'Thigh',
  'Knee',
  'Ankle',
  'Neck',
];

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.database});
  final AppDatabase database;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _refresh = 0;
  void refresh() => setState(() => _refresh++);
  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        db: widget.database,
        refresh: refresh,
        onTab: (i) => setState(() => _index = i),
      ),
      MeasurementsPage(db: widget.database, refresh: refresh),
      CalculatorPage(),
      LookbookPage(db: widget.database),
      NotesPage(db: widget.database, refresh: refresh),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MALEEQBERRY',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings and privacy',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SettingsPage(db: widget.database, refresh: refresh),
              ),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten_outlined),
            selectedIcon: Icon(Icons.straighten),
            label: 'Profiles',
          ),
          NavigationDestination(
            icon: Icon(Icons.content_cut_outlined),
            selectedIcon: Icon(Icons.content_cut),
            label: 'Fabric',
          ),
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Lookbook',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Notes',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.db,
    required this.refresh,
    required this.onTab,
  });
  final AppDatabase db;
  final VoidCallback refresh;
  final ValueChanged<int> onTab;
  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<Map<String, Object?>>>(
    future: db.customers(),
    builder: (context, snapshot) {
      final profiles = snapshot.data ?? [];
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: plum,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THE ATELIER COMPANION',
                  style: TextStyle(
                    color: Color(0xFFE8C997),
                    letterSpacing: 2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Thoughtful tailoring,\nbeautifully organised.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 22),
                const SizedBox(height: 14),
                Text(
                  snapshot.hasError
                      ? 'Your local profiles could not be loaded. Please try again.'
                      : !snapshot.hasData
                      ? 'Loading your local profiles...'
                      : profiles.isEmpty
                      ? 'Your private workspace is ready. Start with a customer profile or explore the tools.'
                      : '${profiles.length} profile${profiles.length == 1 ? '' : 's'} saved on this device.',
                  style: const TextStyle(color: Colors.white70, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Profiles',
                  snapshot.hasData ? '${profiles.length}' : '—',
                  Icons.people_alt_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FutureBuilder<int>(
                  future: db.favouriteCount(),
                  builder: (_, s) => _statCard(
                    'Saved styles',
                    s.hasError ? '—' : '${s.data ?? 0}',
                    Icons.favorite_border,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionHeading('Quick tools'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.person_add_alt_1,
                  title: 'New profile',
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileFormPage(db: db),
                      ),
                    );
                    refresh();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionCard(
                  icon: Icons.content_cut,
                  title: 'Fabric estimate',
                  onTap: () => onTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.checkroom,
                  title: 'Browse looks',
                  onTap: () => onTab(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionCard(
                  icon: Icons.note_add_outlined,
                  title: 'Style notes',
                  onTap: () => onTab(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionHeading(
            'Recent profiles',
            trailing: profiles.isNotEmpty
                ? TextButton(
                    onPressed: () => onTab(1),
                    child: const Text('See all'),
                  )
                : null,
          ),
          if (snapshot.hasError)
            const _ErrorCard(
              message: 'Profiles could not be loaded. Please reopen the section and try again.',
            )
          else if (!snapshot.hasData)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (profiles.isEmpty)
            const _EmptyCard(
              icon: Icons.straighten,
              title: 'Your client book starts here',
              message: 'Add a profile to keep measurements and fitting details together on this device.',
            )
          else
            ...profiles
                .take(4)
                .map(
                  (row) => _ProfileTile(
                    row: row,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProfileDetailPage(db: db, id: row['id'] as int),
                        ),
                      );
                      refresh();
                    },
                  ),
                ),
          const SizedBox(height: 22),
          FutureBuilder<List<Map<String, Object?>>>(
            future: db.notes(),
            builder: (context, noteSnapshot) {
              final notes = noteSnapshot.data ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeading(
                    'Recent style notes',
                    trailing: notes.isEmpty
                        ? null
                        : TextButton(
                            onPressed: () => onTab(4),
                            child: const Text('See all'),
                          ),
                  ),
                  if (noteSnapshot.hasError)
                    const _ErrorCard(
                      message: 'Recent notes could not be loaded.',
                    )
                  else if (notes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Your latest fabric and fitting notes will appear here.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    )
                  else
                    ...notes
                        .take(3)
                        .map(
                          (note) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.edit_note, color: plum),
                              title: Text('${note['title']}'),
                              subtitle: Text(
                                '${note['fabric_type'] ?? 'No fabric recorded'}',
                              ),
                              onTap: () => _noteDialog(
                                context,
                                db,
                                existing: note,
                                onSaved: refresh,
                              ),
                            ),
                          ),
                        ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Text(
            'Your customer information stays in this app’s private storage. No account or connection is used.',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4),
          ),
        ],
      );
    },
  );
}

Widget _statCard(String label, String number, IconData icon) => Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Icon(icon, color: gold),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: plum,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ],
    ),
  ),
);

class MeasurementsPage extends StatefulWidget {
  const MeasurementsPage({super.key, required this.db, required this.refresh});
  final AppDatabase db;
  final VoidCallback refresh;
  @override
  State<MeasurementsPage> createState() => _MeasurementsPageState();
}

class _MeasurementsPageState extends State<MeasurementsPage> {
  String query = '';
  bool alpha = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search profiles',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              IconButton(
                tooltip: alpha
                    ? 'Sort by recently updated'
                    : 'Sort alphabetically',
                onPressed: () => setState(() => alpha = !alpha),
                icon: Icon(alpha ? Icons.sort_by_alpha : Icons.access_time),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, Object?>>>(
            key: ValueKey('$query-$alpha'),
            future: widget.db.customers(search: query, alpha: alpha),
            builder: (context, s) {
              if (s.hasError) {
                return const _ErrorCard(
                  message: 'Profiles could not be loaded.',
                );
              }
              final rows = s.data ?? [];
              if (rows.isEmpty) {
                return const _EmptyCard(
                  icon: Icons.person_search_outlined,
                  title: 'No profiles found',
                  message: 'Add a customer profile to record measurements.',
                );
              }
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: rows
                    .map(
                      (r) => _ProfileTile(
                        row: r,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProfileDetailPage(
                                db: widget.db,
                                id: r['id'] as int,
                              ),
                            ),
                          );
                          widget.refresh();
                          if (mounted) setState(() {});
                        },
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileFormPage(db: widget.db)),
        );
        widget.refresh();
        if (mounted) setState(() {});
      },
      icon: const Icon(Icons.add),
      label: const Text('Add profile'),
    ),
  );
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.row, required this.onTap});
  final Map<String, Object?> row;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: plum.withValues(alpha: .08),
        child: const Icon(Icons.person_outline, color: plum),
      ),
      title: Text(
        '${row['name']}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${row['reference_number'] ?? 'No reference'} · Updated ${_date(row['updated_at'] as String)}',
      ),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({
    super.key,
    required this.db,
    this.existing,
    this.values = const {},
  });
  final AppDatabase db;
  final Map<String, Object?>? existing;
  final Map<String, double> values;
  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final name = TextEditingController(), reference = TextEditingController();
  final otherNotes = TextEditingController();
  final Map<String, TextEditingController> fields = {};
  String unit = 'cm';
  bool busy = false;
  @override
  void initState() {
    super.initState();
    name.text = '${widget.existing?['name'] ?? ''}';
    reference.text = '${widget.existing?['reference_number'] ?? ''}';
    unit = '${widget.existing?['unit'] ?? 'cm'}';
    if (widget.existing == null) {
      widget.db.defaultUnit().then((value) {
        if (mounted) setState(() => unit = value);
      });
    }
    otherNotes.text = '${widget.existing?['measurement_notes'] ?? ''}';
    for (final f in measureFields) {
      fields[f] = TextEditingController(
        text: widget.values[f]?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    name.dispose();
    reference.dispose();
    otherNotes.dispose();
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a customer name or profile label.'),
        ),
      );
      return;
    }
    final values = <String, double>{};
    for (final e in fields.entries) {
      final text = e.value.text.trim();
      if (text.isEmpty) continue;
      final n = double.tryParse(text);
      if (n == null || n <= 0 || n > 1000) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${e.key}: enter a positive value up to 1000 $unit, or leave blank.',
            ),
          ),
        );
        return;
      }
      values[e.key] = n;
    }
    setState(() => busy = true);
    try {
      await widget.db.saveCustomer(
        id: widget.existing?['id'] as int?,
        name: name.text,
        reference: reference.text.trim().isEmpty ? null : reference.text.trim(),
        measurementNotes: otherNotes.text.trim().isEmpty
            ? null
            : otherNotes.text.trim(),
        unit: unit,
        measures: values,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this profile. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'New profile' : 'Edit profile'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Customer name or label *',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: reference,
          decoration: const InputDecoration(
            labelText: 'Reference number (optional)',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: unit,
          decoration: const InputDecoration(labelText: 'Measurement unit'),
          items: const [
            DropdownMenuItem(value: 'cm', child: Text('Centimetres (cm)')),
            DropdownMenuItem(value: 'in', child: Text('Inches (in)')),
          ],
          onChanged: (v) => setState(() {
            final nextUnit = v ?? unit;
            if (nextUnit != unit) {
              for (final controller in fields.values) {
                final value = double.tryParse(controller.text);
                if (value != null) {
                  controller.text = convertMeasurement(
                    value,
                    unit,
                    nextUnit,
                  ).toStringAsFixed(1);
                }
              }
              unit = nextUnit;
            }
          }),
        ),
        const SizedBox(height: 20),
        const _SectionHeading('Measurements'),
        const SizedBox(height: 5),
        const Text(
          'Leave any field blank when it does not apply. Values are saved in the selected unit.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 12),
        ...measureFields.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(
              controller: fields[f],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: f, suffixText: unit),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: otherNotes,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Other measurement notes',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: busy ? null : save,
          icon: const Icon(Icons.save_outlined),
          label: Text(busy ? 'Saving…' : 'Save profile'),
        ),
      ],
    ),
  );
}

class ProfileDetailPage extends StatefulWidget {
  const ProfileDetailPage({super.key, required this.db, required this.id});
  final AppDatabase db;
  final int id;
  @override
  State<ProfileDetailPage> createState() => _ProfileDetailPageState();
}

class _ProfileDetailPageState extends State<ProfileDetailPage> {
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Object>>(
    future: Future.wait([
      widget.db.customers(),
      widget.db.measurements(widget.id),
      widget.db.measurementHistory(widget.id),
    ]),
    builder: (context, s) {
      if (s.hasError) {
        return const Scaffold(
          body: _ErrorCard(message: 'Could not open this profile.'),
        );
      }
      if (!s.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final rows = s.data![0] as List<Map<String, Object?>>;
      final matches = rows.where((r) => r['id'] == widget.id);
      if (matches.isEmpty) {
        return const Scaffold(
          body: _EmptyCard(
            icon: Icons.person_off_outlined,
            title: 'Profile unavailable',
            message: 'This profile may have been deleted from local storage.',
          ),
        );
      }
      final row = matches.first;
      final values = s.data![1] as Map<String, double>;
      final history = s.data![2] as List<Map<String, Object?>>;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile details'),
          actions: [
            IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileFormPage(
                      db: widget.db,
                      existing: row,
                      values: values,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              '${row['name']}',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: plum,
              ),
            ),
            Text(
              'Reference: ${row['reference_number'] ?? '—'} · ${row['unit']} · Created ${_date(row['created_at'] as String)}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            const _SectionHeading('Saved measurements'),
            if (values.isEmpty)
              const _EmptyCard(
                icon: Icons.straighten,
                title: 'No measurements yet',
                message: 'Edit this profile to add measurements.',
              )
            else
              ...values.entries.map(
                (e) => Card(
                  child: ListTile(
                    title: Text(e.key),
                    trailing: Text(
                      '${e.value} ${row['unit']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: plum,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Text(
              'Other measurement notes: ${row['measurement_notes'] ?? 'None'}',
              style: const TextStyle(color: Colors.black54),
            ),
            if (history.isNotEmpty) ...[
              const SizedBox(height: 18),
              const _SectionHeading('Previous measurement sets'),
              ...history.map((entry) {
                final previous = jsonDecode(
                  entry['snapshot_json'] as String,
                ) as Map<String, dynamic>;
                return Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.history, color: plum),
                    title: Text('Saved ${_date(entry['saved_at'] as String)}'),
                    subtitle: Text('Previous values in ${entry['unit']}'),
                    children: previous.entries
                        .map(
                          (value) => ListTile(
                            dense: true,
                            title: Text(value.key),
                            trailing: Text('${value.value} ${entry['unit']}'),
                          ),
                        )
                        .toList(),
                  ),
                );
              }),
            ],
          ],
        ),
      );
    },
  );
  Future<void> _confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this profile?'),
        content: const Text(
          'Its measurements will be deleted. Linked notes will remain without a profile link.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      try {
        await widget.db.deleteCustomer(widget.id);
        if (context.mounted) {
          Navigator.pop(context);
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not delete this profile. Please try again.'),
            ),
          );
        }
      }
    }
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  Garment garment = Garment.straightGown;
  final length = TextEditingController(text: '140'),
      sleeve = TextEditingController(text: '0'),
      width = TextEditingController(text: '150'),
      allowance = TextEditingController(text: '10'),
      waste = TextEditingController(text: '10');
  FabricEstimate? result;
  String unit = 'cm';
  @override
  void dispose() {
    for (final c in [length, sleeve, width, allowance, waste]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const _SectionHeading('Fabric calculator'),
      const SizedBox(height: 6),
      const Text(
        'A transparent planning estimate based on entered length and fabric width. It does not draft or fit a customer-specific pattern.',
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<Garment>(
        initialValue: garment,
        decoration: const InputDecoration(labelText: 'Garment type'),
        items: Garment.values
            .map(
              (g) => DropdownMenuItem(value: g, child: Text(_garmentLabel(g))),
            )
            .toList(),
        onChanged: (v) => setState(() {
          garment = v ?? garment;
          result = null;
        }),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        initialValue: unit,
        decoration: const InputDecoration(labelText: 'Length unit'),
        items: const [
          DropdownMenuItem(value: 'cm', child: Text('Centimetres')),
          DropdownMenuItem(value: 'in', child: Text('Inches')),
        ],
        onChanged: (v) => setState(() {
          unit = v ?? 'cm';
          result = null;
        }),
      ),
      const SizedBox(height: 12),
      _numField(length, 'Garment length ($unit)'),
      _numField(sleeve, 'Sleeve length ($unit, 0 if none)'),
      _numField(width, 'Fabric width ($unit)'),
      _numField(allowance, 'Cut allowance ($unit)'),
      _numField(waste, 'Waste allowance (%)'),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: calculate,
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Estimate fabric'),
      ),
      if (result case final r?) ...[
        const SizedBox(height: 16),
        Card(
          color: plum,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESTIMATED REQUIREMENT',
                  style: TextStyle(
                    color: Color(0xFFE8C997),
                    letterSpacing: 1.5,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${r.metres.toStringAsFixed(2)} m',
                  style: const TextStyle(
                    fontSize: 31,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Base ${r.baseMetres.toStringAsFixed(2)} m · waste ${r.wasteMetres.toStringAsFixed(2)} m',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  r.assumptions,
                  style: const TextStyle(
                    color: Colors.white,
                    height: 1.4,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Approximation only. Actual requirements depend on body measurements, pattern, style details, fabric width, print direction and cutting skill.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    ],
  );
  Widget _numField(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    ),
  );
  void calculate() {
    double read(TextEditingController c) =>
        double.tryParse(c.text.trim()) ?? double.nan;
    final inch = unit == 'in' ? 2.54 : 1.0;
    try {
      setState(
        () => result = estimateFabric(
          garment: garment,
          garmentLengthCm: read(length) * inch,
          sleeveLengthCm: read(sleeve) * inch,
          fabricWidthCm: read(width) * inch,
          allowanceCm: read(allowance) * inch,
          wastePercent: read(waste),
        ),
      );
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
  }
}

class _Style {
  const _Style(
    this.id,
    this.title,
    this.category,
    this.description,
    this.fabric,
    this.note, [
    this.image = '',
  ]);
  final String id, title, category, description, fabric, note;
  final String image;
}

const _baseStyles = [
  _Style(
    'an_boubou',
    'Flowing Boubou',
    'Ankara Styles',
    'Relaxed silhouette with a broad sleeve and generous drape.',
    'Cotton Ankara, lace',
    'Check print direction and allow room for movement.',
  ),
  _Style(
    'aso_peplum',
    'Peplum Occasion Set',
    'Aso-Ebi',
    'Structured peplum top paired with a fitted skirt.',
    'Lace, brocade',
    'Stabilise waist seam and confirm skirt ease.',
  ),
  _Style(
    'wedding_gown',
    'Classic Wedding Gown',
    'Wedding Styles',
    'Formal floor-length silhouette for a custom pattern.',
    'Satin, mikado',
    'Schedule a toile fitting before final construction.',
  ),
  _Style(
    'casual_shift',
    'Everyday Shift',
    'Casual Wear',
    'Simple knee-length easy fit.',
    'Cotton, linen',
    'Pre-shrink fabric and finish seams neatly.',
  ),
  _Style(
    'office_set',
    'Office Two-Piece',
    'Office Wear',
    'A clean jacket and straight skirt combination.',
    'Suiting, crepe',
    'Check sleeve mobility and lining ease.',
  ),
  _Style(
    'trad_agbada',
    'Traditional Agbada',
    'Traditional Wear',
    'Layered traditional silhouette with embroidered detail.',
    'Cotton, jacquard',
    'Plan embroidery placement before cutting.',
  ),
  _Style(
    'wrap_dress',
    'Wrap Dress',
    'Dresses',
    'Adjustable wrap front with a soft waist tie.',
    'Viscose, crepe',
    'Reinforce tie points and check overlap.',
  ),
  _Style(
    'skirt_blouse',
    'Skirt and Blouse',
    'Skirts and Blouses',
    'Coordinated separates with individually fitted pieces.',
    'Lace and lining',
    'Take skirt and bodice measurements separately.',
  ),
  _Style(
    'kaftan',
    'Tailored Kaftan',
    'Kaftans',
    'Long, generous cut with a refined neckline.',
    'Linen, cotton',
    'Review width and desired ease before cutting.',
  ),
  _Style(
    'mens_tunic',
    'Modern Tunic',
    'Men’s Styles',
    'Long tunic with a clean collar and side vents.',
    'Cotton, brocade',
    'Confirm chest ease and vent depth.',
  ),
  _Style(
    'child_dress',
    'Children’s Party Dress',
    'Children’s Styles',
    'Comfort-focused dress with room to grow.',
    'Cotton, Ankara',
    'Use soft finishes and check movement ease.',
  ),
];

const _styleAssets = <String, List<String>>{
  'an_boubou': [
    'ankara_01.jpg',
    'ankara_02.jpg',
    'ankara_03.jpg',
    'ankara_full_length_feature.jpg',
  ],
  'aso_peplum': ['aso_ebi_01.jpg', 'aso_ebi_02.jpg', 'aso_ebi_03.jpg'],
  'casual_shift': ['casual_01.jpg', 'casual_02.jpg', 'casual_03.jpg'],
  'child_dress': [
    'childrens_styles_01.jpg',
    'childrens_styles_02.jpg',
    'childrens_styles_03.jpg',
  ],
  'wrap_dress': ['dresses_01.jpg', 'dresses_02.jpg', 'dresses_03.jpg'],
  'kaftan': ['kaftans_01.jpg', 'kaftans_02.jpg', 'kaftans_03.jpg'],
  'mens_tunic': [
    'mens_styles_01.jpg',
    'mens_styles_02.jpg',
    'mens_styles_03.jpg',
  ],
  'office_set': ['office_01.jpg', 'office_02.jpg', 'office_03.jpg'],
  'skirt_blouse': [
    'skirts_blouses_01.jpg',
    'skirts_blouses_02.jpg',
    'skirts_blouses_03.jpg',
  ],
  'trad_agbada': [
    'traditional_01.jpg',
    'traditional_02.jpg',
    'traditional_03.jpg',
  ],
  'wedding_gown': ['wedding_01.jpg', 'wedding_02.jpg', 'wedding_03.jpg'],
};

final styles = _baseStyles
    .expand((style) {
      final folder = switch (style.id) {
        'an_boubou' => 'ankara',
        'aso_peplum' => 'aso_ebi',
        'casual_shift' => 'casual',
        'child_dress' => 'childrens_styles',
        'wrap_dress' => 'dresses',
        'kaftan' => 'kaftans',
        'mens_tunic' => 'mens_styles',
        'office_set' => 'office',
        'skirt_blouse' => 'skirts_blouses',
        'trad_agbada' => 'traditional',
        'wedding_gown' => 'wedding',
        _ => '',
      };
      final files = _styleAssets[style.id] ?? const <String>[];
      return files.indexed.map((entry) {
        final (index, file) = entry;
        return _Style(
          index == 0 ? style.id : '${style.id}_$index',
          index == 0 ? style.title : '${style.title} ${index + 1}',
          style.category,
          style.description,
          style.fabric,
          style.note,
          'assets/images/lookbook/$folder/$file',
        );
      });
    })
    .toList(growable: false);

class LookbookPage extends StatefulWidget {
  const LookbookPage({super.key, required this.db});
  final AppDatabase db;
  @override
  State<LookbookPage> createState() => _LookbookPageState();
}

class _LookbookPageState extends State<LookbookPage> {
  String category = 'All', query = '';
  bool favouritesOnly = false;
  Set<String> favouriteIds = {};
  final cats = ['All', ..._baseStyles.map((s) => s.category).toSet()];
  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    try {
      final results = await Future.wait(
        styles.map((s) async => (s.id, await widget.db.isFavourite(s.id))),
      );
      if (mounted) {
        setState(
          () => favouriteIds = {
            for (final (id, isFavourite) in results)
              if (isFavourite) id,
          },
        );
      }
    } catch (_) {
      if (mounted) setState(() => favouriteIds = {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = styles
        .where(
          (s) =>
              (category == 'All' || s.category == category) &&
              '${s.title} ${s.category} ${s.description}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();
    final visibleStyles = favouritesOnly
        ? filtered.where((s) => favouriteIds.contains(s.id)).toList()
        : filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search styles and categories',
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              IconButton(
                tooltip: favouritesOnly ? 'Show all styles' : 'Show favourites',
                onPressed: () =>
                    setState(() => favouritesOnly = !favouritesOnly),
                icon: Icon(
                  favouritesOnly ? Icons.favorite : Icons.favorite_border,
                  color: plum,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: cats
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: c == category,
                      onSelected: (_) => setState(() => category = c),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 700 ? 3 : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .73,
                ),
                itemCount: visibleStyles.length,
                itemBuilder: (context, i) => _StyleCard(
                  style: visibleStyles[i],
                  db: widget.db,
                  changed: _loadFavourites,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.style,
    required this.db,
    required this.changed,
  });
  final _Style style;
  final AppDatabase db;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: db.isFavourite(style.id),
    builder: (context, s) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(style.title),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _styleImage(style, height: 360),
                  const SizedBox(height: 14),
                  Text(style.description),
                  const SizedBox(height: 8),
                  Text('Fabric: ${style.fabric}'),
                  const SizedBox(height: 8),
                  Text('Tailoring note: ${style.note}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _styleImage(style)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          style.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          style.category,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      try {
                        await db.toggleFavourite(style.id);
                        changed();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not update this favourite. Please try again.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: Icon(
                      s.data == true ? Icons.favorite : Icons.favorite_border,
                      color: plum,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _styleImage(_Style style, {double? height}) => Image.asset(
  style.image,
  height: height,
  width: double.infinity,
  fit: BoxFit.contain,
  alignment: Alignment.center,
  errorBuilder: (_, _, _) => Container(
    height: height,
    color: cream,
    alignment: Alignment.center,
    child: const Icon(Icons.checkroom_outlined, size: 36, color: gold),
  ),
  frameBuilder: (context, child, frame, syncLoaded) =>
      syncLoaded || frame != null
      ? child
      : Container(
          height: height,
          color: cream,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
);

class NotesPage extends StatefulWidget {
  const NotesPage({super.key, required this.db, required this.refresh});
  final AppDatabase db;
  final VoidCallback refresh;
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  String query = '';
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(14),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search notes',
          ),
          onChanged: (v) => setState(() => query = v),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Map<String, Object?>>>(
          future: widget.db.notes(search: query),
          builder: (context, s) {
            if (s.hasError) {
              return const _ErrorCard(message: 'Notes could not be loaded.');
            }
            final notes = s.data ?? [];
            if (notes.isEmpty) {
              return const _EmptyCard(
                icon: Icons.edit_note,
                title: 'No style notes yet',
                message: 'Keep fabric choices and fitting instructions in one private place.',
              );
            }
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: notes
                  .map(
                    (n) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: plum,
                        ),
                        title: Text('${n['title']}'),
                        subtitle: Text(
                          '${n['fabric_type'] ?? 'No fabric'} · ${_date(n['updated_at'] as String)}',
                        ),
                        onTap: () => _noteDialog(
                          context,
                          widget.db,
                          existing: n,
                          onSaved: () => setState(() {}),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Delete this note?'),
                                content: const Text(
                                  'This note will be permanently removed from this device.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await widget.db.deleteNote(n['id'] as int);
                              if (mounted) setState(() {});
                            }
                          },
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: FilledButton.icon(
          onPressed: () =>
              _noteDialog(context, widget.db, onSaved: () => setState(() {})),
          icon: const Icon(Icons.add),
          label: const Text('New style note'),
        ),
      ),
    ],
  );
}

Future<void> _noteDialog(
  BuildContext context,
  AppDatabase db, {
  Map<String, Object?>? existing,
  required VoidCallback onSaved,
}) async {
  final customers = await db.customers();
  if (!context.mounted) return;
  int? customerId = existing?['customer_id'] as int?;
  String? styleId = existing?['style_id'] as String?;
  final title = TextEditingController(text: '${existing?['title'] ?? ''}'),
      fabric = TextEditingController(text: '${existing?['fabric_type'] ?? ''}'),
      color = TextEditingController(text: '${existing?['colour'] ?? ''}'),
      instructions = TextEditingController(
        text: '${existing?['instructions'] ?? ''}',
      ),
      extra = TextEditingController(
        text: '${existing?['additional_notes'] ?? ''}',
      );
  final form = GlobalKey<FormState>();
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(existing == null ? 'New style note' : 'Edit style note'),
        content: Form(
          key: form,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: customerId ?? -1,
                    decoration: const InputDecoration(
                      labelText: 'Customer profile (optional)',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: -1,
                        child: Text('No linked profile'),
                      ),
                      ...customers.map(
                        (profile) => DropdownMenuItem(
                          value: profile['id'] as int,
                          child: Text('${profile['name']}'),
                        ),
                      ),
                    ],
                    onChanged: (value) => setDialogState(
                      () => customerId = value == null || value == -1
                          ? null
                          : value,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: styleId ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Lookbook reference (optional)',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('No selected style'),
                      ),
                      ...styles.map(
                        (style) => DropdownMenuItem(
                          value: style.id,
                          child: Text(style.title),
                        ),
                      ),
                    ],
                    onChanged: (value) => setDialogState(
                      () => styleId = value == null || value.isEmpty
                          ? null
                          : value,
                    ),
                  ),
                  TextFormField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Note title'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Add a title' : null,
                  ),
                  TextField(
                    controller: fabric,
                    decoration: const InputDecoration(labelText: 'Fabric type'),
                  ),
                  TextField(
                    controller: color,
                    decoration: const InputDecoration(labelText: 'Colour'),
                  ),
                  TextField(
                    controller: instructions,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Design and tailoring instructions',
                    ),
                  ),
                  TextField(
                    controller: extra,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Additional notes',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              try {
                await db.saveNote(
                  id: existing?['id'] as int?,
                  customerId: customerId,
                  styleId: styleId,
                  title: title.text.trim(),
                  fabric: fabric.text.trim(),
                  colour: color.text.trim(),
                  instructions: instructions.text.trim(),
                  extra: extra.text.trim(),
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  onSaved();
                }
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Could not save this note. Please try again.',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  for (final c in [title, fabric, color, instructions, extra]) {
    c.dispose();
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.db, required this.refresh});
  final AppDatabase db;
  final VoidCallback refresh;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings & privacy')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: ListTile(
            leading: Icon(Icons.shield_outlined, color: plum),
            title: Text('Private by design'),
            subtitle: Text(
              'No login, ads, analytics, cloud sync or network features. Your records remain in local app storage.',
            ),
          ),
        ),
        StatefulBuilder(
          builder: (context, setLocalState) => FutureBuilder<String>(
            future: db.defaultUnit(),
            builder: (context, snapshot) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<String>(
                initialValue: snapshot.data ?? 'cm',
                decoration: const InputDecoration(
                  labelText: 'Default measurement unit',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'cm',
                    child: Text('Centimetres (cm)'),
                  ),
                  DropdownMenuItem(value: 'in', child: Text('Inches (in)')),
                ],
                onChanged: (value) async {
                  if (value == null) return;
                  try {
                    await db.setDefaultUnit(value);
                    setLocalState(() {});
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not save the default unit. Please try again.',
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: const Text('Help & how to use MALEEQBERRY'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HelpPage()),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy policy'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PrivacyPage()),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever_outlined, color: plum),
          title: const Text('Delete all local data'),
          subtitle: const Text(
            'Permanently removes profiles, measurements, notes and favourites.',
          ),
          onTap: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Delete all local data?'),
                content: const Text(
                  'This cannot be undone. All customer profiles, measurements, style notes and saved favourites on this device will be permanently deleted.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Delete everything'),
                  ),
                ],
              ),
            );
            if (yes == true) {
              try {
                await db.deleteAll();
                refresh();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Local data deleted.')),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not delete local data. Try again.'),
                    ),
                  );
                }
              }
            }
          },
        ),
        const Divider(),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Uninstalling MALEEQBERRY or clearing its app data can permanently remove locally stored records. No cloud backup or synchronisation is provided.',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5),
          ),
        ),
      ],
    ),
  );
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Help')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _HelpSection(
          title: 'Customer measurements',
          text: 'Create a profile, enter the measurements you have taken, and save each fitting. Editing a profile keeps the previous measurement set in its history. Choose centimetres or inches for each profile.',
        ),
        _HelpSection(
          title: 'Fabric calculator',
          text: 'Choose a garment and enter its length, fabric width and optional sleeve length. Allowances and waste are included in the estimate. Treat the result as a planning guide and verify it against your pattern and cutting layout.',
        ),
        _HelpSection(
          title: 'Lookbook',
          text: 'Search or filter the locally bundled style images. Use the heart to save a favourite; the heart control above the catalogue shows only saved styles. Tap an image card to view its details.',
        ),
        _HelpSection(
          title: 'Your records',
          text: 'Customer profiles, measurement history, notes and favourites are stored in this app on this device. Use Settings to set a default unit or permanently delete all local records.',
        ),
        _HelpSection(
          title: 'Offline use',
          text: 'The app does not require an account or internet connection for its measurement, calculator and lookbook features.',
        ),
      ],
    ),
  );
}

class _HelpSection extends StatelessWidget {
  const _HelpSection({required this.title, required this.text});
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: plum, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.45),
          ),
        ],
      ),
    ),
  );
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy policy')),
    body: const SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Text(
        'MALEEQBERRY — Offline Measurement & Lookbook App\n\nEffective date: 9 December 2026\n\nMALEEQBERRY is designed to work offline. No account or login is required.\n\nCustomer measurement profiles and style notes are stored in the app’s private local database on this device. The app does not transmit personal data to a developer-operated server. The app does not use advertising or analytics SDKs and displays no third-party advertising.\n\nThere is no cloud backup or synchronisation in V1. You can delete an individual profile or note, or delete all local data in Settings. Uninstalling the app or clearing its application data may permanently remove locally stored information.\n\nThe application does not provide export or sharing of user records.\n\nPublisher contact details: [Publisher email to be supplied]\n\nThis policy describes the current V1 implementation. Publisher contact information and a public policy URL must be supplied before store publication.',
        style: TextStyle(height: 1.55),
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text, {this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: plum,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: plum,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
    child: Column(
      children: [
        Icon(icon, size: 38, color: gold),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, color: plum),
        ),
        const SizedBox(height: 5),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54, height: 1.4),
        ),
      ],
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      ),
    ),
  );
}

String _date(String value) {
  final d = DateTime.tryParse(value)?.toLocal();
  if (d == null) return value;
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

String _garmentLabel(Garment g) => switch (g) {
  Garment.straightGown => 'Straight gown',
  Garment.flareGown => 'Flare gown',
  Garment.aLineDress => 'A-line dress',
  Garment.mermaidDress => 'Mermaid dress',
  Garment.bubu => 'Bubu',
  Garment.kaftan => 'Kaftan',
  Garment.skirtAndBlouse => 'Skirt and blouse',
  Garment.wrapper => 'Wrapper',
  Garment.trousers => 'Trousers',
  Garment.shirt => 'Shirt',
  Garment.jumpsuit => 'Jumpsuit',
};
