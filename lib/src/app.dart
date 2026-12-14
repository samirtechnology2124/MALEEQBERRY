import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'screens/home_shell.dart';

const plum = Color(0xFF32104F);
const royalPurple = Color(0xFF542477);
const gold = Color(0xFFC9A45C);
const cream = Color(0xFFF8F4ED);
const charcoal = Color(0xFF28232C);
const mutedGrey = Color(0xFF827B86);
const subtleBorder = Color(0xFFE9E1EC);

class MaleeqberryApp extends StatelessWidget {
  const MaleeqberryApp({super.key, required this.database});
  final AppDatabase database;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MALEEQBERRY',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: plum,
        primary: plum,
        onPrimary: Colors.white,
        secondary: gold,
        onSecondary: charcoal,
        surface: const Color(0xFFFFFFFF),
        onSurface: charcoal,
        outline: subtleBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: plum,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w800,
          color: plum,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shadowColor: plum.withValues(alpha: .06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: subtleBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: mutedGrey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: subtleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: royalPurple, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: gold.withValues(alpha: .22),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? plum : mutedGrey,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: plum,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    ),
    home: HomeShell(database: database),
  );
}
