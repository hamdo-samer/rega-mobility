import 'package:driver_app/screens/dashboard.dart';
import 'package:driver_app/screens/forgot_password_screen.dart';
import 'package:driver_app/screens/signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import '../brand_colors.dart';
import '../localization/app_localizations.dart';
import '../helper/helper_functions.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_validator.dart';
import '../widgets/language_selector.dart';
import '../widgets/loading_dialog.dart';
import '../widgets/saber_auth_background.dart';
import '../widgets/snackbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  HelperFunctions helperFunctions = HelperFunctions();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void loginFormValidation() {
    final loginIdentifier = emailController.text.trim();
    final password = passwordController.text.trim();

    if (loginIdentifier.isEmpty || password.isEmpty) {
      displaySnackBar(context.tr('all_fields_required'), context);
    } else if (!FormValidator.isValidEmail(loginIdentifier)) {
      displaySnackBar(context.tr('invalid_email'), context);
    } else {
      loginUser(loginIdentifier);
    }
  }

  Future<void> loginUser(String loginIdentifier) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final driverRecordNotFound = context.tr('driver_record_not_found');
    final loginSuccessDriver = context.tr('login_success_driver');
    final databaseLoginError = _databaseLoginErrorMessage(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: loginIdentifier,
        password: passwordController.text.trim(),
      );

      final String response = await helperFunctions.retrieveDriverData();

      if (response == "error") {
        if (rootNavigator.canPop()) {
          rootNavigator.pop();
        }
        await FirebaseAuth.instance.signOut();
        if (messenger.mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(driverRecordNotFound),
              backgroundColor: SaberPalette.cardGrey,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (rootNavigator.canPop()) {
          rootNavigator.pop();
        }

        if (mounted) {
          displaySnackBar(loginSuccessDriver, context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (c) => const Dashboard()),
          );
        }
      }
    } on FirebaseAuthException catch (exp) {
      if (rootNavigator.canPop()) {
        rootNavigator.pop();
      }
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
      }
    } catch (_) {
      if (rootNavigator.canPop()) {
        rootNavigator.pop();
      }
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        displaySnackBar(databaseLoginError, context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SaberAuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                children: [
                  const _AuthHeader(),

                  const SizedBox(height: 28),

                  SaberLogoMark(
                    asset: "assets/images/userapplogo.png",
                    size: MediaQuery.of(context).size.width * .46,
                  ),

                  const SizedBox(height: 18),

                  Text(
                    context.tr('login_driver'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: SaberPalette.whiteText,
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6, top: 24),
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: emailController,
                          label: context.tr('driver_email'),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 22),

                        CustomTextField(
                          controller: passwordController,
                          label: context.tr('driver_password'),
                          isPassword: true,
                        ),

                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (c) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              context.tr('forgot_password'),
                              style: const TextStyle(
                                color: SaberPalette.goldAccent,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        ElevatedButton(
                          onPressed: loginFormValidation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SaberPalette.goldAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 80,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            context.tr('login'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: "MontserratBold",
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 2),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (c) => const SignUpScreen()),
                      );
                    },
                    child: Text(
                      context.tr('no_account_signup'),
                      style: const TextStyle(color: SaberPalette.whiteText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String loginIdentifierLabel(BuildContext context) {
  return switch (Localizations.localeOf(context).languageCode) {
    'ar' => 'البريد الإلكتروني أو رقم الهاتف',
    'tr' => 'E-posta veya telefon',
    _ => 'Email or phone number',
  };
}

String phoneValidationMessage(BuildContext context) {
  final languageCode = Localizations.localeOf(context).languageCode;

  return switch (languageCode) {
    'ar' =>
      'رقم الهاتف غير صحيح. أدخل البريد الإلكتروني أو رقم هاتف مثل: +905XXXXXXXXX أو 05XXXXXXXXX',
    'tr' =>
      'Telefon numarası geçersiz. E-posta veya +905XXXXXXXXX / 05XXXXXXXXX gibi bir telefon girin.',
    _ =>
      'Invalid phone number. Enter an email or a phone like +905XXXXXXXXX or 05XXXXXXXXX.',
  };
}

String _databaseLoginErrorMessage(BuildContext context) {
  return context.tr('account_check_failed');
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            SaberPalette.blackBackground,
            SaberPalette.goldAccent.withValues(alpha: 0.80),
            SaberPalette.goldAccent.withValues(alpha: 0.70),
            SaberPalette.blackBackground.withValues(alpha: 0.80),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'REGA',
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                fontFamily: 'MontserratBold',
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LanguageSelector(compact: true),
            ),
          ],
        ),
      ),
    );
  }
}
