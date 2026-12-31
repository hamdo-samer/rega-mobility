import 'package:firebase_database/firebase_database.dart';

class FormValidator {
  // 1. التحقق من البريد الإلكتروني
  static bool isValidEmail(String email) {
    return RegExp(
      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
    ).hasMatch(email.trim());
  }

  // 2. التحقق من كلمة المرور
  static bool isValidPassword(String password, {int minLength = 8}) {
    return password.trim().length >= minLength;
  }

  // 3. التحقق من الاسم (تم تقليل الحد الأدنى لـ 3 ليكون منطقياً للأسماء العربية/التركية)
  static bool isValidName(String name, {int minLength = 6}) {
    return name.trim().length >= minLength;
  }

  // 4. دالة التحقق من الهاتف (المطورة)
  static bool isRealPhoneNumber(String phone) {
    // النمط الجديد:
    // ^(05|5|7|9) -> يبدأ بـ 05 (تركيا) أو 5 (دول أخرى) أو 7 (العراق) أو 9 (سوريا)
    // \d{8,12} -> يتبعها من 8 إلى 12 رقم
    // $ -> نهاية النص
    return RegExp(r"^(05|5|7|9)\d{8,12}$").hasMatch(phone.trim());
  }

  // 5. التحقق من عدم وجود الهاتف مسبقاً في حساب مستخدم أو سائق آخر
  static Future<bool> isPhoneUnique(String phone, String currentUid) async {
    final db = FirebaseDatabase.instance.ref();

    // فحص المستخدمين
    final usersSnapshot = await db
        .child('users')
        .orderByChild('phone')
        .equalTo(phone)
        .once();
    if (usersSnapshot.snapshot.value != null) {
      final Map users = usersSnapshot.snapshot.value as Map;
      for (var key in users.keys) {
        if (key != currentUid) return false; // معناه الرقم موجود عند مستخدم آخر
      }
    }

    // فحص السائقين
    final driversSnapshot = await db
        .child('drivers')
        .orderByChild('phone')
        .equalTo(phone)
        .once();
    if (driversSnapshot.snapshot.value != null) {
      final Map drivers = driversSnapshot.snapshot.value as Map;
      for (var key in drivers.keys) {
        if (key != currentUid) return false; // معناه الرقم موجود عند سائق آخر
      }
    }

    return true; // الرقم متاح وغير مستخدم
  }
}
