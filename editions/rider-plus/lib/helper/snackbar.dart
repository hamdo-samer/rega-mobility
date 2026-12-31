import 'package:flutter/material.dart';

// داخل ملف snackbar.dart
void displaySnackBar(String text, BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        text,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: const Color(0xFFC6A75E), // خلفية ذهبية للتنبيه
      behavior: SnackBarBehavior.floating, // لجعلها تظهر بشكل عائم
      duration: const Duration(seconds: 2),
    ),
  );
}
