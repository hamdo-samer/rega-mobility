import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData iconData;
  final bool isObscure;
  final TextInputType keyboardType; // إضافة نوع لوحة المفاتيح

  const CustomTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.iconData,
    this.isObscure = false,
    this.keyboardType = TextInputType.text, // الافتراضي نصي
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        keyboardType: keyboardType, // ربط نوع الإدخال
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Icon(iconData, color: const Color(0xFFC6A75E)), // اللون الذهبي المميز
          labelStyle: const TextStyle(color: Colors.white70),
          
          // الحواف في الحالة الطبيعية
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white24, width: 1),
          ),
          
          // الحواف عند الضغط على الحقل
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFC6A75E), width: 2),
          ),
          
          // الحواف في حالة وجود خطأ (اختياري)
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          
          filled: true,
          fillColor: Colors.grey[900]?.withValues(alpha:0.5), // خلفية داكنة خفيفة لتمييز الحقل
        ),
      ),
    );
  }
}