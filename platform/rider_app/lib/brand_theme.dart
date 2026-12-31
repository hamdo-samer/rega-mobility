import 'package:flutter/material.dart';

import 'brand_colors.dart';

ThemeData buildSaberTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: 'Montserrat',
  );

  return base.copyWith(
    scaffoldBackgroundColor: SaberPalette.blackBackground,
    colorScheme: const ColorScheme.dark(
      primary: SaberPalette.goldAccent,
      secondary: SaberPalette.goldAccent,
      surface: SaberPalette.cardGrey,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: SaberPalette.whiteText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: SaberPalette.cardGrey,
      foregroundColor: SaberPalette.goldAccent,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: SaberPalette.goldAccent,
        fontFamily: 'MontserratBold',
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(color: SaberPalette.goldAccent),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: SaberPalette.cardGrey,
      selectedItemColor: SaberPalette.goldAccent,
      unselectedItemColor: SaberPalette.whiteText.withValues(alpha: 0.58),
      type: BottomNavigationBarType.fixed,
      elevation: 12,
    ),
    cardTheme: CardThemeData(
      color: SaberPalette.cardGrey,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: SaberPalette.goldAccent.withValues(alpha: 0.24),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SaberPalette.cardGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: SaberPalette.goldAccent.withValues(alpha: 0.28),
      thickness: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SaberPalette.cardGrey,
      contentTextStyle: const TextStyle(color: SaberPalette.whiteText),
      actionTextColor: SaberPalette.goldAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: SaberPalette.goldAccent.withValues(alpha: 0.32),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: SaberPalette.cardGrey,
      textStyle: const TextStyle(color: SaberPalette.whiteText),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: SaberPalette.goldAccent,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(fontFamily: 'MontserratBold'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SaberPalette.cardGrey,
      labelStyle: const TextStyle(color: SaberPalette.whiteText),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white24, width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: SaberPalette.goldAccent,
          width: 1.8,
        ),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: SaberPalette.whiteText,
      displayColor: SaberPalette.whiteText,
    ),
  );
}
