import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../ManageInfo/common_methods.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_dialog.dart';
import '../main.dart';
import 'signup_screen.dart';
import 'support_chat_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginScreen> {
  TextEditingController identifierController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  CommonMethods cMethods = CommonMethods();

  // وظائف الدعم الفني
  void _makePhoneCall() async {
    final Uri url = Uri(scheme: 'tel', path: '+15550100100');
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  void _sendEmail() async {
    final locale = AppLocalizations.of(context)!;
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'contact@example.invalid',
      queryParameters: {'subject': locale.support_center},
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      cMethods.displaySnackBar("Could not open email app", context);
    }
  }

  void _showSupportOptions() {
    var locale = AppLocalizations.of(context)!;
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
              locale.support_center,
              style: const TextStyle(
                color: Color(0xFFC6A75E),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              locale.support_desc,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            _buildSupportItem(
              icon: Icons.chat_outlined,
              title: locale.live_chat,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SupportChatScreen()),
                );
              },
            ),
            _buildSupportItem(
              icon: Icons.phone_in_talk_outlined,
              title: locale.call_us,
              onTap: () {
                Navigator.pop(context);
                _makePhoneCall();
              },
            ),
            _buildSupportItem(
              icon: Icons.alternate_email_outlined,
              title: locale.email_us,
              onTap: () {
                Navigator.pop(context);
                _sendEmail();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFC6A75E)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Colors.white24,
        size: 14,
      ),
      onTap: onTap,
    );
  }

  validateForm() {
    var locale = AppLocalizations.of(context)!;
    if (identifierController.text.trim().isEmpty) {
      cMethods.displaySnackBar(locale.errEmail, context);
    } else if (passwordController.text.trim().length < 8) {
      cMethods.displaySnackBar(locale.errPass, context);
    } else {
      loginDriver();
    }
  }
  loginDriver() async {
    var locale = AppLocalizations.of(context)!;
    String userInput = identifierController.text.trim();
    String password = passwordController.text.trim();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => LoadingDialog(message: locale.pleaseWait),
    );

    try {
      String emailToLogin = userInput;

      // 1. البحث بالرقم إذا كان المدخل أرقاماً فقط
      if (RegExp(r'^[0-9]+$').hasMatch(userInput)) {
        DatabaseReference dbRef = FirebaseDatabase.instance.ref().child(
          "drivers",
        );
        DatabaseEvent event = await dbRef
            .orderByChild("phone")
            .equalTo(userInput)
            .once();

        if (event.snapshot.exists && event.snapshot.value != null) {
          final Map driversMap = event.snapshot.value as Map;
          String driverUID = driversMap.keys.first;
          emailToLogin = driversMap[driverUID]["email"].toString();
        } else {
          if (!mounted) return;
          Navigator.pop(context);
          // "رقم الهاتف غير مسجل"
          cMethods.displaySnackBar(locale.errorNotDriver, context);
          return;
        }
      }

      // 2. Auth Login
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: emailToLogin, password: password);

      if (userCredential.user != null) {
        DataSnapshot snap = await FirebaseDatabase.instance
            .ref()
            .child("drivers")
            .child(userCredential.user!.uid)
            .get();

        if (snap.exists) {
          var verifiedVal = snap.child("isVerified").value;
          bool isVerified =
              (verifiedVal == true ||
              verifiedVal.toString().toLowerCase() == "true");

          if (!mounted) return;
          Navigator.pop(context);

          if (isVerified) {
            Navigator.pushReplacementNamed(context, '/dashboard');
          } else {
            await FirebaseAuth.instance.signOut();
            cMethods.displaySnackBar(locale.errorNotVerified, context);
          }
        } else {
          await FirebaseAuth.instance.signOut();
          if (!mounted) return;
          Navigator.pop(context);
          cMethods.displaySnackBar(locale.errorNotDriver, context);
        }
      }
    } on FirebaseAuthException catch (e) {
      debugPrint("$e");
      if (!mounted) return;
      Navigator.pop(context);
      // رسالة خطأ معربة من ملفاتك (بيانات الدخول غير صحيحة)
      cMethods.displaySnackBar(locale.errLoginFailed, context);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      cMethods.displaySnackBar(e.toString(), context);
    }
  }

  forgotPasswordDialog() {
    var locale = AppLocalizations.of(context)!;
    TextEditingController forgotEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D1F22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          locale.forgotPass,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.errEmail,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: forgotEmailController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "contact@example.invalid",
                hintStyle: TextStyle(color: Colors.white24),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC6A75E)),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC6A75E), width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              locale.back,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC6A75E),
            ),
            onPressed: () async {
              String email = forgotEmailController.text.trim();
              if (email.isEmpty || !email.contains("@")) {
                cMethods.displaySnackBar(locale.errEmail, context);
                return;
              }
              await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
              if (!mounted) return;
              Navigator.pop(context);
              cMethods.displaySnackBar(locale.emailResetSent, context);
            },
            child: Text(
              locale.next,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var locale = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/userapplogo.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.7)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _showSupportOptions,
                        icon: const Icon(
                          Icons.support_agent,
                          color: Color(0xFFC6A75E),
                          size: 30,
                        ),
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.dark(
                            surface: Color(0xFF0D1F22),
                          ),
                        ),
                        child: PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.language,
                            color: Color(0xFFC6A75E),
                            size: 30,
                          ),
                          onSelected: (String code) =>
                              MyApp.setLocale(context, Locale(code)),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'ar',
                              child: Text(
                                locale.settingsLanguageArabic,
                                style: const TextStyle(
                                  color: Color(0xFFC6A75E),
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'en',
                              child: Text(
                                locale.settingsLanguageEnglish,
                                style: const TextStyle(
                                  color: Color(0xFFC6A75E),
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'tr',
                              child: Text(
                                locale.settingsLanguageTurkish,
                                style: const TextStyle(
                                  color: Color(0xFFC6A75E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          locale.login.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC6A75E),
                          ),
                        ),
                        const SizedBox(height: 40),
                        CustomTextField(
                          controller: identifierController,
                          labelText: "${locale.email} / ${locale.phone}",
                          iconData: Icons.login,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          controller: passwordController,
                          labelText: locale.password,
                          iconData: Icons.lock_outline,
                          isObscure: true,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => forgotPasswordDialog(),
                            child: Text(
                              locale.forgotPass,
                              style: const TextStyle(color: Color(0xFFC6A75E)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => cMethods
                              .checkConnectivity(context)
                              .then((value) => validateForm()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC6A75E),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            locale.login.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1F22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (c) => const SignupScreen(),
                              ),
                            ),
                            child: Text(
                              locale.noAccount,
                              style: const TextStyle(
                                color: Color(0xFFC6A75E),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
