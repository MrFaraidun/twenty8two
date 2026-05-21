import 'package:flutter/material.dart';

class AppTheme {
  // Core Colors (Dark)
  static const Color background = Color(0xFF1A1C19);
  static const Color cardBackground = Color(0xFF2C2D2A);
  static const Color primaryAccent = Color.fromARGB(
    255,
    142,
    192,
    4,
  ); // Lime-green
  static const Color primaryText = Colors.white;
  static const Color iconLight = Colors.black;
  static const Color iconblack = Colors.white;
  static const Color secondaryText = Color(0xFF8A8A8A);

  // Core Colors (Light)
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightCardBackground = Colors.white;
  static const Color lightPrimaryText = Color(0xFF1A1C19);

  static String _font(String languageCode) =>
      languageCode == 'en' ? 'SpaceGrotesk' : 'Vazirmatn';

  static TextTheme _buildTextTheme(String languageCode, {required bool dark}) {
    final String f = _font(languageCode);
    final Color text = dark ? primaryText : lightPrimaryText;
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: f,
        color: text,
        fontWeight: FontWeight.bold,
        fontSize: 48,
      ),
      displayMedium: TextStyle(
        fontFamily: f,
        color: text,
        fontWeight: FontWeight.bold,
        fontSize: 36,
      ),
      bodyLarge: TextStyle(fontFamily: f, color: text, fontSize: 16),
      bodyMedium: TextStyle(fontFamily: f, color: secondaryText, fontSize: 14),
      bodySmall: TextStyle(
        fontFamily: f,
        color: secondaryText,
        fontSize: 12,
        letterSpacing: 1.5,
      ),
      titleLarge: TextStyle(
        fontFamily: f,
        color: text,
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
      titleMedium: TextStyle(
        fontFamily: f,
        color: dark ? primaryAccent : lightPrimaryText,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
      labelLarge: TextStyle(
        fontFamily: f,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }

  static TextStyle _getAppBarTextStyle(String languageCode, Color color) {
    return TextStyle(
      fontFamily: _font(languageCode),
      color: color,
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.2,
    );
  }

  static TextStyle _buttonTextStyle(String languageCode) => TextStyle(
    fontFamily: _font(languageCode),
    fontWeight: FontWeight.bold,
    fontSize: 16,
    letterSpacing: 1.2,
  );

  static ThemeData darkTheme(String languageCode) {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryAccent,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        secondary: primaryAccent,
        surface: cardBackground,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _getAppBarTextStyle(languageCode, primaryAccent),
        iconTheme: const IconThemeData(color: primaryText),
      ),
      textTheme: _buildTextTheme(languageCode, dark: true),
      cardTheme: CardThemeData(
        color: cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: background,
          textStyle: _buttonTextStyle(languageCode),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryAccent,
          side: const BorderSide(color: primaryAccent, width: 2),
          textStyle: _buttonTextStyle(languageCode),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return background;
          return secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return primaryAccent;
          return cardBackground;
        }),
      ),
    );
  }

  static ThemeData lightTheme(String languageCode) {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      primaryColor: primaryAccent,
      colorScheme: const ColorScheme.light(
        primary: primaryAccent,
        secondary: primaryAccent,
        surface: lightCardBackground,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _getAppBarTextStyle(languageCode, lightPrimaryText),
        iconTheme: const IconThemeData(color: lightPrimaryText),
      ),
      textTheme: _buildTextTheme(languageCode, dark: false),
      cardTheme: CardThemeData(
        color: lightCardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: background,
          textStyle: _buttonTextStyle(languageCode),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: lightPrimaryText,
          side: const BorderSide(color: lightPrimaryText, width: 2),
          textStyle: _buttonTextStyle(languageCode),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return background;
          return lightCardBackground;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return primaryAccent;
          return secondaryText;
        }),
      ),
    );
  }
}
