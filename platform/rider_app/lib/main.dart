import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/brand_theme.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/manageInfo/manage_info.dart';
import 'package:rider_app/screens/home_screen.dart';
import 'package:rider_app/screens/login_screen.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint("REGA RIDER APP: main started");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("REGA RIDER APP: Firebase initialized");
  await _activateAppCheck();
  await _printAppCheckDebugToken();
  await AppLocaleController.instance.init();

  runApp(const MyApp());
}

Future<void> _activateAppCheck() async {
  const recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_V3_SITE_KEY');
  const useDebugAppCheck = bool.fromEnvironment('USE_DEBUG_APP_CHECK');
  if (kIsWeb && recaptchaSiteKey.isEmpty) {
    debugPrint('Firebase App Check web site key is not configured.');
    return;
  }

  await FirebaseAppCheck.instance.activate(
    providerWeb: kIsWeb ? ReCaptchaV3Provider(recaptchaSiteKey) : null,
    providerAndroid: useDebugAppCheck
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: useDebugAppCheck
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );
}

Future<void> _printAppCheckDebugToken() async {
  const useDebugAppCheck = bool.fromEnvironment('USE_DEBUG_APP_CHECK');
  if (!kDebugMode || !useDebugAppCheck) {
    return;
  }

  try {
    final token = await FirebaseAppCheck.instance
        .getToken(true)
        .timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            debugPrint('REGA RIDER APP CHECK DEBUG TOKEN: getToken timed out');
            return null;
          },
        );

    if (token == null || token.isEmpty) {
      debugPrint('REGA RIDER APP CHECK DEBUG TOKEN: token is null or empty');
      return;
    }

    debugPrint('REGA RIDER APP CHECK DEBUG TOKEN: $token');
  } catch (error) {
    debugPrint('REGA RIDER APP CHECK DEBUG TOKEN ERROR: $error');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppLocaleController.instance,
      builder: (context, _) {
        return ChangeNotifierProvider(
          create: (context) => ManageInfo(),
          child: MaterialApp(
            title: 'REGA Rider',
            debugShowCheckedModeBanner: false,
            locale: AppLocaleController.instance.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localeResolutionCallback: (locale, supportedLocales) {
              return AppLocalizations.resolveLocale(locale);
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildSaberTheme(),
            home: const AuthGate(),
          ),
        );
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }

        return FutureBuilder<bool>(
          future: _hasRiderRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (roleSnapshot.data == true) {
              return const HomeScreen();
            }

            FirebaseAuth.instance.signOut();
            return const LoginScreen();
          },
        );
      },
    );
  }

  Future<bool> _hasRiderRole(String uid) async {
    final riderSnapshot = await FirebaseDatabase.instance
        .ref()
        .child('allUsers')
        .child(uid)
        .once()
        .timeout(const Duration(seconds: 12));
    final driverSnapshot = await FirebaseDatabase.instance
        .ref()
        .child('allDrivers')
        .child(uid)
        .once()
        .timeout(const Duration(seconds: 12));

    return riderSnapshot.snapshot.value != null &&
        driverSnapshot.snapshot.value == null;
  }
}
