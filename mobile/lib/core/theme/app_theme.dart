import 'package:material_ui/material_ui.dart';

class AppTheme {
  static final ThemeData industrial = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF15191E),

    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFF9800),
      brightness: Brightness.dark,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF202830),
      foregroundColor: Colors.white,
    ),
  );
}
