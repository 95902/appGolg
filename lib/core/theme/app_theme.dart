import 'package:flutter/material.dart';

class AppTheme {
  static const Color golfGreen = Color(0xFF1B4D3E);
  static const Color mintGreen = Color(0xFF7ED7C1);
  static const Color azureBlue = Color(0xFF4A90E2);
  static const Color sunnyYellow = Color(0xFFFFD93D);
  static const Color pearlGray = Color(0xFFF8F9FA);
  
  static ThemeData get theme => ThemeData(
    primarySwatch: MaterialColor(0xFF1B4D3E, {
      50: golfGreen.withOpacity(0.1),
      100: golfGreen.withOpacity(0.2),
      200: golfGreen.withOpacity(0.3),
      300: golfGreen.withOpacity(0.4),
      400: golfGreen.withOpacity(0.5),
      500: golfGreen,
      600: golfGreen.withOpacity(0.7),
      700: golfGreen.withOpacity(0.8),
      800: golfGreen.withOpacity(0.9),
      900: golfGreen,
    }),
    appBarTheme: AppBarTheme(
      backgroundColor: golfGreen,
      foregroundColor: Colors.white,
    ),
  );
} 