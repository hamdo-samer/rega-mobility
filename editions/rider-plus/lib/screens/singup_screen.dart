import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../helper/auth_service.dart';
import '../helper/form_validator.dart';
import '../helper/snackbar.dart';
import '../l10n/app_localizations.dart';
import '../user_info.dart';
import 'home_screen.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/dialogs/progress_dialog.dart';
import 'login_screen.dart';

class SingUpScreen extends StatefulWidget {
  const SingUpScreen({super.key});

  @override
  State<SingUpScreen> createState() => _SingUpScreenState();
}

class _SingUpScreenState extends State<SingUpScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Cross-role uniqueness check for email and phone.
  Future<String?> checkGlobalExists(String email, String phone) async {
    try {
      final db = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: "https://demo-ride-local-default-rtdb.firebaseio.com/",
      ).ref();

      // 1. فحص الإيميل في جداول الركاب والسائقين
      final uEmail = await db
          .child("users")
          .orderByChild("email")
          .equalTo(email)
          .get();
      final dEmail = await db
          .child("drivers")
          .orderByChild("email")
          .equalTo(email)
          .get();
      if (uEmail.exists || dEmail.exists) return "email";

      // 2. فحص الهاتف في جداول الركاب والسائقين
      final uPhone = await db
          .child("users")
          .orderByChild("phone")
          .equalTo(phone)
          .get();
      final dPhone = await db
          .child("drivers")
          .orderByChild("phone")
          .equalTo(phone)
          .get();
      if (uPhone.exists || dPhone.exists) return "phone";

      return null; // لا يوجد تكرار، البيانات متاحة للتسجيل
    } catch (e) {
      debugPrint("Database Error during global check: $e");
      return null;
    }
  }

  Future<void> singupFormValidation() async {
    final locale = AppLocalizations.of(context)!;
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // 1. التحقق من ملء جميع الحقول
    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty) {
      displaySnackBar(locale.errorRequired, context);
      return;
    }

    // 2. التحقق من الاسم (أكبر من 6 أحرف)
    if (!FormValidator.isValidName(name, minLength: 7)) {
      displaySnackBar(locale.errorName, context);
      return;
    }

    // 3. التحقق من صيغة الهاتف
    if (!FormValidator.isRealPhoneNumber(phone)) {
      displaySnackBar(locale.errorPhone, context);
      return;
    }

    // 4. التحقق من صيغة البريد الإلكتروني
    if (!FormValidator.isValidEmail(email)) {
      displaySnackBar(locale.errorEmail, context);
      return;
    }

    // 5. التحقق من قوة كلمة المرور
    if (!FormValidator.isValidPassword(password)) {
      displaySnackBar(locale.errorPassword, context);
      return;
    }

    // إظهار واجهة التحميل
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const ProgressDialog(),
    );

    try {
      // ✅ إجراء الفحص الأمني العالمي (تجنب تكرار الحسابات)
      String? duplicateType = await checkGlobalExists(email, phone);

      if (duplicateType != null) {
        if (mounted) Navigator.pop(context); // إغلاق التحميل
        if (duplicateType == "email") {
          displaySnackBar(locale.errorEmailInUse, context);
        } else {
          displaySnackBar(locale.errorPhone, context);
        }
        return;
      }

      // إنشاء الحساب في نظام التوثيق (Firebase Auth)
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // ✅ حفظ البيانات في قاعدة البيانات مع تحديد الرابط يدوياً لضمان الدقة
      await FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: "https://demo-ride-local-default-rtdb.firebaseio.com/",
      ).ref().child("users").child(userCredential.user!.uid).set({
        "uid": userCredential.user!.uid,
        "name": name,
        "phone": phone,
        "email": email,
        "createdAt": ServerValue.timestamp,
        "status": "active",
        "role": "rider",
        // Explicit source markers used by Admin panel filters and reports.
        "sourceApp": "rider",
        "accountType": "rider",
      });

      // جلب بيانات المستخدم الحالية للذاكرة
      await readCurrentUserInfo();

      if (mounted) {
        Navigator.pop(context); // إغلاق التحميل
        // الانتقال للشاشة الرئيسية واستبدال شاشة التسجيل
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (c) => const HomeScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      displaySnackBar(e.message ?? locale.errorDefault, context);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Signup Error: $e");
      displaySnackBar(locale.errorDefault, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 60),
          Image.asset("assets/images/appstore.png", height: 120),
          const SizedBox(height: 20),
          Text(
            locale.createAccount,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              color: Color(0xFFC6A75E),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),
          CustomTextField(controller: nameController, label: locale.fullName),
          const SizedBox(height: 16),
          CustomTextField(
            controller: phoneController,
            label: locale.phoneNumber,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: emailController,
            label: locale.email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: passwordController,
            label: locale.password,
            isPassword: true,
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: singupFormValidation,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC6A75E),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              locale.createAccountBtn.toUpperCase(),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => AuthService.signInWithGoogle(context),
            icon: const Icon(
              Icons.g_mobiledata,
              size: 35,
              color: Color(0xFFC6A75E),
            ),
            label: Text(
              locale.googleSignIn,
              style: const TextStyle(color: Colors.white),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              side: const BorderSide(color: Color(0xFFC6A75E)),
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (c) => const LoginScreen()),
            ),
            child: Text(
              locale.alreadyHaveAccount,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
