import 'package:flutter/material.dart';
import '../brand_colors.dart';

void displaySnackBar(String text, BuildContext context) {
  final sB = SnackBar(
    content: Text(text),
    backgroundColor: SaberPalette.cardGrey,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: SaberPalette.goldAccent.withValues(alpha: 0.32)),
    ),
  );

  ScaffoldMessenger.of(context).showSnackBar(sB);
}
