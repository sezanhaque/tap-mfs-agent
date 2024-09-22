import 'package:flutter/material.dart';

ThemeData dark = ThemeData(
  fontFamily: 'Roboto',
  primaryColor: Color(0xFFffbd5c),
  secondaryHeaderColor: Color(0xFF009f67),
  disabledColor: Color(0xFF6f7275),
  brightness: Brightness.dark,
  hintColor: Color(0xFFbebebe),
  cardColor: Colors.black,
  colorScheme: ColorScheme.dark(
    primary: Color(0xFFffbd5c),
    secondary: Color(0xFFffbd5c), // Use secondary instead of accentColor
    error: Color(0xFFdd3135), // Error color now in colorScheme
    onPrimary: Colors.black, // Text/Icon color on primary
    onSecondary: Colors.white, // Text color on secondary
  ),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: Color(0xFFEF7822), // Use primary color for CircularProgressIndicator
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor:
          Color(0xFFffbd5c), // Replaces primary with foregroundColor
    ),
  ),
);
