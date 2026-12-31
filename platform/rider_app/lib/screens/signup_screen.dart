import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:rider_app/brand_colors.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/screens/login_screen.dart';
import 'package:rider_app/widgets/auth_error_message.dart';
import 'package:rider_app/widgets/form_validator.dart';
import 'package:rider_app/widgets/language_selector.dart';
import 'package:rider_app/widgets/loading_dialog.dart';
import 'package:rider_app/widgets/saber_auth_background.dart';
import 'package:rider_app/widgets/snackbar.dart';

import '../widgets/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  String selectedPhoneCountryCode = _phoneCountryOptions.first.code;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void signupFormValidation() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty) {
      displaySnackBar(context.tr('all_fields_required'), context);
    } else if (!FormValidator.isValidName(name)) {
      displaySnackBar(context.tr('name_min'), context);
    } else if (!FormValidator.isValidPhoneForCountry(
      phone,
      selectedPhoneCountryCode,
    )) {
      displaySnackBar(
        _phoneValidationMessage(context, selectedPhoneCountryCode),
        context,
      );
    } else if (!FormValidator.isValidEmail(email)) {
      displaySnackBar(context.tr('invalid_email'), context);
    } else if (!FormValidator.isValidPassword(password)) {
      displaySnackBar(context.tr('password_min'), context);
    } else {
      createUserAccount();
    }
  }

  Future<void> createUserAccount() async {
    showDialog(
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      final User? fbUser =
          (await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          )).user;
      if (!mounted) return;

      if (fbUser == null) {
        throw FirebaseAuthException(
          code: "user-not-created",
          message: context.tr('error_occurred'),
        );
      }

      await _saveUserInfo(fbUser);

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('account_created_login'), context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (c) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (exp) {
      if (exp.code == 'email-already-in-use') {
        await _createUserProfileForExistingAuthEmail();
        return;
      }

      if (exp.code == 'phone-reservation-failed') {
        await FirebaseAuth.instance.currentUser?.delete();
      }

      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('error_occurred'), context);
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _createUserProfileForExistingAuthEmail() async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (!mounted) return;

      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: "user-not-created",
          message: context.tr('error_occurred'),
        );
      }

      final userSnapshot = await FirebaseDatabase.instance
          .ref("allUsers")
          .child(user.uid)
          .once();
      final driverSnapshot = await FirebaseDatabase.instance
          .ref("allDrivers")
          .child(user.uid)
          .once();

      if (userSnapshot.snapshot.value != null) {
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(_roleAlreadyExistsMessage(context), context);
        await FirebaseAuth.instance.signOut();
        return;
      }

      if (driverSnapshot.snapshot.value != null) {
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(_oppositeRoleExistsMessage(context), context);
        await FirebaseAuth.instance.signOut();
        return;
      }

      await _saveUserInfo(user);
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('account_created_login'), context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (c) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (exp) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('error_occurred'), context);
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _saveUserInfo(User fbUser) async {
    final phone =
        "$selectedPhoneCountryCode${FormValidator.normalizePhoneNumber(phoneController.text)}";

    final Map dateOfUser = {
      "email": emailController.text.trim().toLowerCase(),
      "name": nameController.text.trim(),
      "phone": phone,
      "phoneCountryCode": selectedPhoneCountryCode,
      "id": fbUser.uid,
    };

    try {
      await FirebaseDatabase.instance
          .ref("phoneNumbers")
          .child("riders")
          .child(phone)
          .set(fbUser.uid);
    } catch (_) {
      throw FirebaseAuthException(code: "phone-reservation-failed");
    }

    await FirebaseDatabase.instance
        .ref("allUsers")
        .child(fbUser.uid)
        .set(dateOfUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SaberAuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
              child: Column(
                children: [
                  const _AuthHeader(),

                  const SizedBox(height: 28),

                  SaberLogoMark(
                    asset: "assets/images/logo.png",
                    size: MediaQuery.of(context).size.width * .46,
                  ),

                  const SizedBox(height: 18),

                  Text(
                    context.tr('signup_user'),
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
                          controller: nameController,
                          label: context.tr('user_name'),
                        ),

                        const SizedBox(height: 22),

                        Row(
                          children: [
                            SizedBox(
                              width: 128,
                              child: DropdownButtonFormField<String>(
                                dropdownColor: SaberPalette.cardGrey,
                                initialValue: selectedPhoneCountryCode,
                                style: const TextStyle(
                                  color: SaberPalette.whiteText,
                                  fontSize: 14,
                                ),
                                decoration: _phoneInputDecoration(),
                                items: _phoneCountryOptions.map((country) {
                                  return DropdownMenuItem(
                                    value: country.code,
                                    child: Text(country.label),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    selectedPhoneCountryCode = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomTextField(
                                controller: phoneController,
                                label: context.tr('user_phone'),
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        CustomTextField(
                          controller: emailController,
                          label: context.tr('user_email'),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 22),

                        CustomTextField(
                          controller: passwordController,
                          label: context.tr('user_password'),
                          isPassword: true,
                        ),

                        const SizedBox(height: 32),

                        ElevatedButton(
                          onPressed: signupFormValidation,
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
                            context.tr('create_account'),
                            style: const TextStyle(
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
                        MaterialPageRoute(builder: (c) => const LoginScreen()),
                      );
                    },
                    child: Text(
                      context.tr('have_account_login'),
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

class _CountryPhoneOption {
  final String label;
  final String code;

  const _CountryPhoneOption({required this.label, required this.code});
}

const List<_CountryPhoneOption> _phoneCountryOptions = [
  _CountryPhoneOption(label: 'TR +90', code: '+90'),
  _CountryPhoneOption(label: 'IQ +964', code: '+964'),
  _CountryPhoneOption(label: 'SY +963', code: '+963'),
];

InputDecoration _phoneInputDecoration() {
  return InputDecoration(
    filled: true,
    fillColor: SaberPalette.cardGrey,
    labelText: 'Code',
    labelStyle: const TextStyle(fontSize: 14, color: SaberPalette.whiteText),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.white24, width: 0.8),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: SaberPalette.goldAccent, width: 1.8),
    ),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  );
}

String _phoneValidationMessage(BuildContext context, String countryCode) {
  final languageCode = Localizations.localeOf(context).languageCode;
  final example = switch (countryCode) {
    '+90' => '5XXXXXXXXX',
    '+964' => '7XXXXXXXXX',
    '+963' => '9XXXXXXXX',
    _ => 'XXXXXXXXX',
  };

  return switch (languageCode) {
    'ar' =>
      'رقم الهاتف غير صحيح. أدخل الرقم المحلي بدون رمز الدولة. مثال: $example',
    'tr' =>
      'Telefon numarası geçersiz. Ülke kodu olmadan yerel numarayı girin. Örnek: $example',
    _ =>
      'Invalid phone number. Enter the local number without the country code. Example: $example',
  };
}

String _roleAlreadyExistsMessage(BuildContext context) {
  return switch (Localizations.localeOf(context).languageCode) {
    'ar' => 'هذا البريد الإلكتروني مسجل كراكب بالفعل.',
    'tr' => 'Bu e-posta zaten yolcu olarak kayıtlı.',
    _ => 'This email is already registered as a rider.',
  };
}

String _oppositeRoleExistsMessage(BuildContext context) {
  return switch (Localizations.localeOf(context).languageCode) {
    'ar' => 'هذا البريد مسجل كسائق ولا يمكن استخدامه في تطبيق الراكب.',
    'tr' => 'Bu e-posta surucu hesabina ait; yolcu uygulamasinda kullanilamaz.',
    _ =>
      'This email is registered as a driver and cannot be used in the rider app.',
  };
}

String accountCreatedPhoneLoginPendingMessage(BuildContext context) {
  return switch (Localizations.localeOf(context).languageCode) {
    'ar' => 'تم إنشاء حساب الراكب. يمكنك الدخول بالبريد الآن.',
    'tr' => 'Yolcu hesabı oluşturuldu. Şimdi e-posta ile giriş yapabilirsiniz.',
    _ => context.tr('account_created_login'),
  };
}

String phoneAlreadyUsedMessage(BuildContext context) {
  return switch (Localizations.localeOf(context).languageCode) {
    'ar' => 'رقم الهاتف مستخدم مسبقاً.',
    'tr' => 'Bu telefon numarası zaten kullanılıyor.',
    _ => context.tr('auth_phone_already_in_use'),
  };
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
