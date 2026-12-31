import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:users_app/screens/support_chat_screen.dart';
import '../main.dart';
import '../widgets/custom_text_field.dart';
import '../helper/snackbar.dart';
import '../helper/auth_service.dart';
import '../widgets/dialogs/progress_dialog.dart';
import '../l10n/app_localizations.dart';
import '../user_info.dart';
import 'home_screen.dart';
import 'singup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Security: send reset email only for rider records in `users`.
  void showForgotPasswordDialog() {
    final locale = AppLocalizations.of(context)!;
    final TextEditingController forgotEmailController = TextEditingController();
    bool isLoaderActive = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF0D1F22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              locale.forgotPass,
              style: const TextStyle(color: Color(0xFFC6A75E)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  locale.errorEmail,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: forgotEmailController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isLoaderActive,
                  decoration: InputDecoration(
                    hintText: "contact@example.invalid",
                    hintStyle: const TextStyle(color: Colors.white30),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFC6A75E)),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFC6A75E),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoaderActive ? null : () => Navigator.pop(context),
                child: Text(
                  locale.back,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC6A75E),
                ),
                onPressed: isLoaderActive
                    ? null
                    : () async {
                        String email = forgotEmailController.text.trim();
                        if (email.isEmpty || !email.contains("@")) {
                          displaySnackBar(locale.errorEmail, context);
                          return;
                        }

                        setDialogState(() => isLoaderActive = true);

                        try {
                          // Verify rider ownership before sending reset email.
                          final DatabaseReference usersRef = FirebaseDatabase
                              .instance
                              .ref()
                              .child("users");
                          final DatabaseEvent event = await usersRef
                              .orderByChild("email")
                              .equalTo(email)
                              .once();

                          if (event.snapshot.exists &&
                              event.snapshot.value != null) {
                            await FirebaseAuth.instance.sendPasswordResetEmail(
                              email: email,
                            );
                            if (!mounted) return;
                            Navigator.pop(context);
                            displaySnackBar(locale.emailResetSent, context);
                          } else {
                            if (!mounted) return;
                            setDialogState(() => isLoaderActive = false);
                            displaySnackBar(locale.errorNot, context);
                          }
                        } catch (e) {
                          if (!mounted) return;
                          setDialogState(() => isLoaderActive = false);
                          displaySnackBar(locale.errorDefault, context);
                        }
                      },
                child: isLoaderActive
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        locale.next,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Support options shown from login screen.
  void _showSupportOptions() {
    final locale = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1F22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              locale.supportCenter,
              style: const TextStyle(
                color: Color(0xFFC6A75E),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(
                Icons.chat_outlined,
                color: Color(0xFFC6A75E),
              ),
              title: Text(
                locale.liveChat,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SupportChatScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.phone_in_talk_outlined,
                color: Color(0xFFC6A75E),
              ),
              title: Text(
                locale.callUs,
                style: const TextStyle(color: Colors.white),
              ), // تأكد من وجود المفتاح في ARB
              onTap: () {
                /* أضف كود الاتصال هنا */
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Login flow with role guard (rider only).
  Future<void> loginFormValidation() async {
    final userInput = emailController.text.trim();
    final password = passwordController.text.trim();
    final locale = AppLocalizations.of(context)!;

    if (userInput.isEmpty || password.isEmpty) {
      displaySnackBar(locale.errorRequired, context);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const ProgressDialog(),
    );

    try {
      String emailToLogin = userInput;

      // أ. البحث بالهاتف في عقدة users حصراً
      if (RegExp(r'^[0-9]+$').hasMatch(userInput)) {
        DatabaseEvent event = await FirebaseDatabase.instance
            .ref()
            .child("users")
            .orderByChild("phone")
            .equalTo(userInput)
            .once();

        if (event.snapshot.exists) {
          Map data = event.snapshot.value as Map;
          emailToLogin = data[data.keys.first]["email"];
        } else {
          if (!mounted) return;
          Navigator.pop(context);
          displaySnackBar(locale.errorInvalidCredential, context);
          return;
        }
      }

      // ب. محاولة الدخول
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: emailToLogin, password: password);

      // ج. فحص الرتبة النهائية (لضمان عدم دخول سائق هنا)
      DataSnapshot snap = await FirebaseDatabase.instance
          .ref()
          .child("users")
          .child(userCredential.user!.uid)
          .get();

      if (snap.exists) {
        await readCurrentUserInfo();
        if (!mounted) return;
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (c) => const HomeScreen()),
        );
      } else {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(locale.errorNotRider, context);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      displaySnackBar(locale.errorInvalidCredential, context);
    }
  }

  void showLanguageDialog() {
    final locale = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          locale.selectLanguageTitle,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        backgroundColor: const Color(0xFF0D1F22),
        children: [
          _buildLanguageOption(locale.settingsLanguageEnglish, "en"),
          _buildLanguageOption(locale.settingsLanguageArabic, "ar"),
          _buildLanguageOption(locale.settingsLanguageTurkish, "tr"),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String name, String code) {
    return SimpleDialogOption(
      onPressed: () async {
        await MyApp.setLocale(context, Locale(code));
        if (!mounted) return;
        Navigator.pop(context);
      },
      child: Text(name, style: const TextStyle(color: Colors.white)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              Image.asset("assets/images/userapplogo.png", fit: BoxFit.contain),
              const SizedBox(height: 7),
              Text(
                locale.login,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFC6A75E),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    CustomTextField(
                      controller: emailController,
                      label: "${locale.email} / ${locale.phoneNumber}",
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: passwordController,
                      label: locale.password,
                      isPassword: true,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: showForgotPasswordDialog,
                        child: Text(
                          locale.forgotPass,
                          style: const TextStyle(color: Color(0xFFC6A75E)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: loginFormValidation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC6A75E),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        locale.login.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => AuthService.signInWithGoogle(context),
                      icon: const Icon(
                        Icons.g_mobiledata,
                        size: 30,
                        color: Color(0xFFC6A75E),
                      ),
                      label: Text(
                        locale.googleSignIn,
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFC6A75E)),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SingUpScreen()),
                ),
                child: Text(
                  locale.dontHaveAccount,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          // زر اللغة وزر الدعم الفني في الأعلى
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.language, color: Color(0xFFC6A75E)),
              onPressed: showLanguageDialog,
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.support_agent, color: Color(0xFFC6A75E)),
              onPressed: _showSupportOptions,
            ),
          ),
        ],
      ),
    );
  }
}
