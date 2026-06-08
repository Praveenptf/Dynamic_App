import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  bool _dark = false;
  Color _seed = Colors.teal;
  String _font = 'Roboto';

  ThemeMode get mode => _dark ? ThemeMode.dark : ThemeMode.light;
  String get font => _font;
  Color get seed => _seed;
  int get signature => Object.hash(_dark, _seed.toARGB32(), _font);

  ThemeData get lightTheme => _buildTheme(Brightness.light);
  ThemeData get darkTheme => _buildTheme(Brightness.dark);

  ThemeData _buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _font,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        color: isDark ? scheme.surfaceContainerHighest : scheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: TextStyle(color: scheme.onSurface),
      ),
    );
  }

  void toggleMode(bool value) {
    if (_dark == value) return;
    _dark = value;
    notifyListeners();
  }

  void setSeed(Color value) {
    if (_seed == value) return;
    _seed = value;
    notifyListeners();
  }

  void setFont(String value) {
    if (_font == value) return;
    _font = value;
    notifyListeners();
  }
}
