import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_dialog.dart';
import 'car_info_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isAgreed = false;

  // 1. التحقق من صحة رقم الهاتف (يدعم تركيا، سوريا، العراق)
  bool isRealPhoneNumber(String phone) {
    return RegExp(r"^(05|5|7|9)\d{8,11}$").hasMatch(phone.trim());
  }

  // 2. التحقق الاحترافي من البريد الإلكتروني
  bool isValidEmail(String email) {
    return RegExp(
      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
    ).hasMatch(email.trim());
  }

  // 3. فحص هل السائق أو المستخدم مسجل مسبقاً في قاعدة البيانات
  Future<bool> checkGlobalExists(String email, String phone) async {
    try {
      // فحص في جدول السائقين
      DatabaseReference driversRef = FirebaseDatabase.instance.ref().child("drivers");
      
      // نبحث عن الإيميل
      DataSnapshot dEmail = await driversRef.orderByChild("personal_info/email").equalTo(email).get();
      // نبحث عن الهاتف
      DataSnapshot dPhone = await driversRef.orderByChild("personal_info/phone").equalTo(phone).get();

      // فحص في جدول المستخدمين (الركاب)
      DatabaseReference usersRef = FirebaseDatabase.instance.ref().child("users");
      DataSnapshot uEmail = await usersRef.orderByChild("email").equalTo(email).get();
      DataSnapshot uPhone = await usersRef.orderByChild("phone").equalTo(phone).get();

      // إذا وجد في أي مكان نرجع true
      return dEmail.exists || dPhone.exists || uEmail.exists || uPhone.exists;
    } catch (e) {
      debugPrint("خطأ في فحص البيانات: $e");
      return false;
    }
  }

  // 4. منطق زر "التالي" والتحقق من الحقول
  validateAndNext() async {
    var locale = AppLocalizations.of(context)!;
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (name.length < 3) {
      displaySnackBar(locale.errName);
    } else if (!isRealPhoneNumber(phone)) {
      displaySnackBar(locale.errPhone);
    } else if (!isValidEmail(email)) {
      displaySnackBar(locale.errEmail);
    } else if (password.length < 8) {
      displaySnackBar(locale.errPass);
    } else if (!isAgreed) {
      displaySnackBar(locale.errorRequired);
    } else {
      // إظهار ديالوج الانتظار
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => LoadingDialog(message: locale.pleaseWait),
      );

      try {
        // فحص وجود الحساب مسبقاً
        bool alreadyExists = await checkGlobalExists(email, phone);

        if (!mounted) return;
        Navigator.pop(context); // إغلاق الديالوج

        if (alreadyExists) {
          // رسالة خطأ إذا كان الحساب موجوداً
          displaySnackBar(locale.errLoginFailed);
        } else {
          // الانتقال لصفحة معلومات السيارة بنجاح
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => CarInfoScreen(
                name: name,
                phone: phone,
                email: email,
                pass: password,
              ),
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(locale.no_internet);
      }
    }
  }

  // عرض رسائل التنبيه (SnackBar)
  displaySnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFFC6A75E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var locale = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          // الخلفية
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/userapplogo.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.8)),

          SafeArea(
            child: Column(
              children: [
                // زر الرجوع
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFFC6A75E),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          Text(
                            locale.personal_info.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC6A75E),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),

                          CustomTextField(
                            controller: nameController,
                            labelText: locale.name,
                            iconData: Icons.person_outline,
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: phoneController,
                            labelText: locale.phone,
                            iconData: Icons.phone_android_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: emailController,
                            labelText: locale.email,
                            iconData: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: passwordController,
                            labelText: locale.password,
                            iconData: Icons.lock_outline,
                            isObscure: true,
                          ),

                          const SizedBox(height: 15),

                          // الموافقة على الشروط
                          Row(
                            children: [
                              Checkbox(
                                value: isAgreed,
                                checkColor: Colors.black,
                                activeColor: const Color(0xFFC6A75E),
                                side: const BorderSide(color: Color(0xFFC6A75E)),
                                onChanged: (value) {
                                  setState(() {
                                    isAgreed = value!;
                                  });
                                },
                              ),
                              Expanded(
                                child: Text(
                                  locale.terms_agree,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),

                          // زر التالي
                          ElevatedButton(
                            onPressed: validateAndNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC6A75E),
                              minimumSize: const Size(double.infinity, 55),
                              elevation: 5,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              locale.next.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}