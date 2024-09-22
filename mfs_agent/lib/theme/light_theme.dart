import 'package:flutter/material.dart';

ThemeData light = ThemeData(
  fontFamily: 'Roboto',
  primaryColor: Color(0xFFEF7822),
  secondaryHeaderColor: Color(0xFF1ED7AA),
  disabledColor: Color(0xFFA0A4A8),
  brightness: Brightness.light,
  hintColor: Color(0xFF9F9F9F),
  cardColor: Colors.white,
  colorScheme: ColorScheme.light(
    primary: Color(0xFFEF7822),
    secondary: Color(0xFF1ED7AA),
    error: Color(0xFFE84D4F), // errorColor is now inside colorScheme
    onPrimary: Colors.white,
    onSecondary: Colors.white,
  ),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: Color(0xFFEF7822), // Use primary color for CircularProgressIndicator
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: Color(0xFFEF7822)),
  ),
);
