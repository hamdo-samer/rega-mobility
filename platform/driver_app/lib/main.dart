import 'dart:async';

import 'package:driver_app/firebase_options.dart';
import 'package:driver_app/brand_theme.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/pushNotificationSystem/push_notification_system.dart';
import 'package:driver_app/screens/dashboard.dart';
import 'package:driver_app/screens/login_screen.dart';
import 'package:driver_app/services/driver_connection_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint("REGA DRIVER APP: main started");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("REGA DRIVER APP: Firebase initialized");
  await _activateAppCheck();
  await _printAppCheckDebugToken();
  await AppLocaleController.instance.init();

  final pushNotificationSystem = PushNotificationSystem();
  await pushNotificationSystem.requestNotificationPermission();
  DriverConnectionManager.instance.attachNavigator(appNavigatorKey);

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
            debugPrint('REGA DRIVER APP CHECK DEBUG TOKEN: getToken timed out');
            return null;
          },
        );

    if (token == null || token.isEmpty) {
      debugPrint('REGA DRIVER APP CHECK DEBUG TOKEN: token is null or empty');
      return;
    }

    debugPrint('REGA DRIVER APP CHECK DEBUG TOKEN: $token');
  } catch (error) {
    debugPrint('REGA DRIVER APP CHECK DEBUG TOKEN ERROR: $error');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppLocaleController.instance,
      builder: (context, _) {
        return ChangeNotifierProvider.value(
          value: DriverConnectionManager.instance,
          child: MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'REGA Driver',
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
          future: _hasDriverRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (roleSnapshot.data == true) {
              return const Dashboard();
            }

            FirebaseAuth.instance.signOut();
            return const LoginScreen();
          },
        );
      },
    );
  }

  Future<bool> _hasDriverRole(String uid) async {
    final driverSnapshot = await FirebaseDatabase.instance
        .ref()
        .child('allDrivers')
        .child(uid)
        .once()
        .timeout(const Duration(seconds: 12));
    final riderSnapshot = await FirebaseDatabase.instance
        .ref()
        .child('allUsers')
        .child(uid)
        .once()
        .timeout(const Duration(seconds: 12));

    return driverSnapshot.snapshot.value != null &&
        riderSnapshot.snapshot.value == null;
  }
}
