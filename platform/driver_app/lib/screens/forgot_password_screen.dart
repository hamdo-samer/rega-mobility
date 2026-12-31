import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/widgets/auth_error_message.dart';
import 'package:driver_app/widgets/custom_text_field.dart';
import 'package:driver_app/widgets/form_validator.dart';
import 'package:driver_app/widgets/loading_dialog.dart';
import 'package:driver_app/widgets/saber_auth_background.dart';
import 'package:driver_app/widgets/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendResetLink() async {
    final email = emailController.text.trim();
    if (!FormValidator.isValidEmail(email)) {
      displaySnackBar(context.tr('invalid_email'), context);
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();
      displaySnackBar(context.tr('reset_link_sent'), context);
      Navigator.pop(context);
    } on FirebaseAuthException catch (exp) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      displaySnackBar(context.tr('error_occurred'), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SaberAuthBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: SaberPalette.whiteText,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  context.tr('reset_password_title'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: SaberPalette.whiteText,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr('reset_password_instructions'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SaberPalette.whiteText,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 28),
                CustomTextField(
                  controller: emailController,
                  label: context.tr('driver_email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: sendResetLink,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SaberPalette.goldAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 42,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    context.tr('send_reset_link'),
                    style: const TextStyle(fontFamily: "MontserratBold"),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
