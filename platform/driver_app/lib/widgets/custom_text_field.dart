import 'package:flutter/material.dart';

import '../brand_colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isPassword;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: SaberPalette.cardGrey,
        labelText: label,
        hintStyle: TextStyle(
          fontSize: 14,
          color: SaberPalette.goldAccent.withValues(alpha: 0.72),
        ),
        labelStyle: const TextStyle(
          fontSize: 14,
          color: SaberPalette.whiteText,
        ),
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
      style: const TextStyle(color: SaberPalette.whiteText, fontSize: 15),
    );
  }
}
