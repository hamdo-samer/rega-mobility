import 'package:driver_app/widgets/custom_text_field.dart';
import 'package:driver_app/widgets/auth_error_message.dart';
import 'package:driver_app/widgets/loading_dialog.dart';
import 'package:driver_app/widgets/saber_auth_background.dart';
import 'package:driver_app/widgets/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../widgets/form_validator.dart';
import '../localization/app_localizations.dart';
import '../brand_colors.dart';
import '../widgets/language_selector.dart';
import 'driver_documents_upload_screen.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController carModelController = TextEditingController();
  TextEditingController carColorController = TextEditingController();
  TextEditingController carNumberController = TextEditingController();
  String selectedPhoneCountryCode = _phoneCountryOptions.first.code;
  String? selectedCarType;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    carModelController.dispose();
    carColorController.dispose();
    carNumberController.dispose();
    super.dispose();
  }

  void signupFormValidation() {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final model = carModelController.text.trim();
    final color = carColorController.text.trim();
    final number = carNumberController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        model.isEmpty ||
        color.isEmpty ||
        number.isEmpty ||
        selectedCarType == null) {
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
      signUpDriverNow();
    }
  }

  Future<void> signUpDriverNow() async {
    showDialog(
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );
      if (!mounted) return;

      final User? fbUser = userCredential.user;
      if (fbUser == null) {
        throw FirebaseAuthException(
          code: "user-not-created",
          message: context.tr('driver_not_created'),
        );
      }

      await _saveDriverInfo(fbUser);

      if (!mounted) return;
      Navigator.pop(context);

      displaySnackBar(context.tr('account_created_login'), context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (c) => DriverDocumentsUploadScreen(driverId: fbUser.uid),
        ),
      );
    } on FirebaseAuthException catch (exp) {
      if (exp.code == 'email-already-in-use') {
        await _createDriverProfileForExistingAuthEmail();
        return;
      }

      if (exp.code == 'phone-reservation-failed') {
        await FirebaseAuth.instance.currentUser?.delete();
      }

      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
      await FirebaseAuth.instance.signOut();
    } catch (exp) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('driver_save_failed'), context);
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _createDriverProfileForExistingAuthEmail() async {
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
          message: context.tr('driver_not_created'),
        );
      }

      final driverSnapshot = await FirebaseDatabase.instance
          .ref()
          .child("allDrivers")
          .child(user.uid)
          .once();
      final draftSnapshot = await FirebaseDatabase.instance
          .ref()
          .child("driverSignupDrafts")
          .child(user.uid)
          .once();
      final riderSnapshot = await FirebaseDatabase.instance
          .ref()
          .child("allUsers")
          .child(user.uid)
          .once();

      if (driverSnapshot.snapshot.value != null) {
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(_roleAlreadyExistsMessage(context), context);
        await FirebaseAuth.instance.signOut();
        return;
      }

      if (riderSnapshot.snapshot.value != null) {
        if (!mounted) return;
        Navigator.pop(context);
        displaySnackBar(_oppositeRoleExistsMessage(context), context);
        await FirebaseAuth.instance.signOut();
        return;
      }

      if (draftSnapshot.snapshot.value != null) {
        await FirebaseDatabase.instance
            .ref()
            .child("driverSignupDrafts")
            .child(user.uid)
            .remove();
      }

      await _saveDriverInfo(user);
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('account_created_login'), context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (c) => DriverDocumentsUploadScreen(driverId: user.uid),
        ),
      );
    } on FirebaseAuthException catch (exp) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(firebaseAuthErrorMessage(context, exp), context);
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('driver_save_failed'), context);
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _saveDriverInfo(User fbUser) async {
    final phone =
        "$selectedPhoneCountryCode${FormValidator.normalizePhoneNumber(phoneController.text)}";

    final Map driverInfo = {
      "email": emailController.text.trim().toLowerCase(),
      "name": nameController.text.trim(),
      "phone": phone,
      "phoneCountryCode": selectedPhoneCountryCode,
      "id": fbUser.uid,
      "carColor": carColorController.text.trim(),
      "carModel": carModelController.text.trim(),
      "carNumber": carNumberController.text.trim(),
      "carType": selectedCarType,
      "documentsUploaded": false,
      "createdAt": ServerValue.timestamp,
    };

    try {
      await FirebaseDatabase.instance
          .ref()
          .child("phoneNumbers")
          .child("drivers")
          .child(phone)
          .set(fbUser.uid);
    } catch (_) {
      throw FirebaseAuthException(code: "phone-reservation-failed");
    }

    await FirebaseDatabase.instance
        .ref()
        .child("driverSignupDrafts")
        .child(fbUser.uid)
        .set(driverInfo);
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
                    context.tr('signup_driver'),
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
                          label: context.tr('driver_name'),
                          keyboardType: TextInputType.text,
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
                                decoration: _phoneInputDecoration(context),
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
                                label: context.tr('driver_phone'),
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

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

                        const SizedBox(height: 32),

                        CustomTextField(
                          controller: carModelController,
                          label: context.tr('car_model'),
                          keyboardType: TextInputType.text,
                        ),

                        const SizedBox(height: 32),

                        CustomTextField(
                          controller: carColorController,
                          label: context.tr('car_color'),
                          keyboardType: TextInputType.text,
                        ),

                        const SizedBox(height: 32),

                        CustomTextField(
                          controller: carNumberController,
                          label: context.tr('car_number'),
                          keyboardType: TextInputType.text,
                        ),

                        const SizedBox(height: 32),

                        DropdownButtonFormField<String>(
                          dropdownColor: SaberPalette.cardGrey,
                          initialValue: selectedCarType,
                          style: const TextStyle(color: SaberPalette.whiteText),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: SaberPalette.cardGrey,
                            labelText: context.tr('car_type'),
                            labelStyle: const TextStyle(
                              fontSize: 14,
                              color: SaberPalette.whiteText,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.white24,
                                width: 0.8,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: SaberPalette.goldAccent,
                                width: 1.8,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: ["SportsCar", "CarSUV", "CarXL", "CarX"].map((
                            carType,
                          ) {
                            return DropdownMenuItem(
                              value: carType,
                              child: Text(carType),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCarType = value;
                            });
                          },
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
                            context.tr('signup'),
                            style: const TextStyle(
                              fontFamily: 'MontserratBold',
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

InputDecoration _phoneInputDecoration(BuildContext context) {
  return InputDecoration(
    filled: true,
    fillColor: SaberPalette.cardGrey,
    labelText: context.tr('country_code'),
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
  final example = switch (countryCode) {
    '+90' => '5XXXXXXXXX',
    '+964' => '7XXXXXXXXX',
    '+963' => '9XXXXXXXX',
    _ => 'XXXXXXXXX',
  };

  return context.tr('invalid_phone_for_country', args: {'example': example});
}

String _roleAlreadyExistsMessage(BuildContext context) {
  return context.tr('driver_email_already_registered');
}

String _oppositeRoleExistsMessage(BuildContext context) {
  return context.tr('email_registered_as_rider');
}

String accountCreatedPhoneLoginPendingMessage(BuildContext context) {
  return context.tr('driver_account_created_pending');
}

String phoneAlreadyUsedMessage(BuildContext context) {
  return context.tr('auth_phone_already_in_use');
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
