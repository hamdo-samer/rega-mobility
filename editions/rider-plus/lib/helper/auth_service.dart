import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:users_app/user_info.dart';
import 'package:users_app/screens/home_screen.dart';
import 'package:users_app/widgets/dialogs/progress_dialog.dart';
import 'package:users_app/helper/snackbar.dart';
import 'package:users_app/l10n/app_localizations.dart';

class AuthService {
  static Future<void> signInWithGoogle(BuildContext context) async {
    final locale = AppLocalizations.of(context)!; // جلب نصوص اللغة الحالية

    try {
      // 1. تسجيل الخروج من أي جلسة سابقة لجوجل لضمان ظهور قائمة اختيار الحسابات
      await GoogleSignIn().signOut();
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      if (!context.mounted) return;

      // 2. إظهار ديالوج الانتظار
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const ProgressDialog(),
      );

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 3. تسجيل الدخول في Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);
      User? firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        // 🛠️ الخطوة الأهم: التأكد أن هذا الإيميل ليس مسجلاً كسائق
        DatabaseReference driverRef = FirebaseDatabase.instance
            .ref()
            .child("drivers")
            .child(firebaseUser.uid);
        DataSnapshot driverSnap = await driverRef.get();

        if (driverSnap.exists) {
          // ❌ إذا كان سائقاً: اطرده من النظام وأظهر رسالة الخطأ بلغة المستخدم
          await GoogleSignIn().signOut();
          await FirebaseAuth.instance.signOut();

          if (context.mounted) {
            Navigator.pop(context); // إغلاق ProgressDialog
            displaySnackBar(locale.errorNotRider, context);
          }
          return;
        }

        // ✅ إذا لم يكن سائقاً، تحقق من وجوده في عقدة users أو أنشئ حساباً جديداً
        DatabaseReference userRef = FirebaseDatabase.instance
            .ref()
            .child("users")
            .child(firebaseUser.uid);
        DataSnapshot userSnap = await userRef.get();

        if (!userSnap.exists) {
          // مستخدم جديد تماماً عبر جوجل
          await userRef.set({
            "uid": firebaseUser.uid,
            "name": firebaseUser.displayName ?? "User",
            "email": firebaseUser.email,
            "phone": "",
            "createdAt": ServerValue.timestamp,
            "status": "active",
            "role": "rider",
            // Explicit source markers used by Admin panel filters and reports.
            "sourceApp": "rider",
            "accountType": "rider",
          });
        }

        // 4. قراءة بيانات المستخدم الحالي (للتخزين المحلي)
        await readCurrentUserInfo();

        if (context.mounted) {
          Navigator.pop(context); // إغلاق ProgressDialog
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (c) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        displaySnackBar(AppLocalizations.of(context)!.errorDefault, context);
      }
    }
  }
}
