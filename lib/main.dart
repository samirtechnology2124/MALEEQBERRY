import 'package:material_ui/material_ui.dart';

import 'src/app.dart';
import 'src/data/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  runApp(MaleeqberryApp(database: database));
}
