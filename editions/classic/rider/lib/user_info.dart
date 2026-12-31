import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart'; // استيراد الداتابيز
import 'package:flutter/material.dart';

String nameOfUser = '';
String phoneOfUser = '';
String emailOfUser = '';
String addressOfUser = '';
String avatarUrlOfUser = '';

Future<void> readCurrentUserInfo() async {
  User? currentFirebaseUser = FirebaseAuth.instance.currentUser;

  if (currentFirebaseUser != null) {
    try {
      // 👈 التعديل هنا: القراءة من Realtime Database بدلاً من Firestore
      DatabaseReference userRef = FirebaseDatabase.instance
          .ref()
          .child("users")
          .child(currentFirebaseUser.uid);

      DataSnapshot snap = await userRef.get();

      if (snap.exists && snap.value != null) {
        Map data = snap.value as Map;

        nameOfUser = data["name"] ?? "";
        phoneOfUser = data["phone"] ?? "";
        emailOfUser = data["email"] ?? "";
        avatarUrlOfUser = data["avatarUrl"] ?? "";

        debugPrint("✅ User Data Synced from Realtime: $nameOfUser");
      }
    } catch (e) {
      debugPrint("❌ Error reading user info: $e");
    }
  }
}

/// دالة لتصفير البيانات عند تسجيل الخروج (ضرورية لنظافة الكود)
void clearUserInfo() {
  nameOfUser = '';
  phoneOfUser = '';
  emailOfUser = '';
  addressOfUser = '';
  avatarUrlOfUser = '';
}
