import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/helper/locale_preferences.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/screens/login_screen.dart';
import 'package:users_app/screens/home_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:users_app/user_info.dart';
import 'firebase_options.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';

// معالج رسائل الخلفية لـ FCM
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  if (FirebaseAuth.instance.currentUser != null) {
    await readCurrentUserInfo();
  }

  runApp(
    ChangeNotifierProvider(
      create: (context) => ManageInfo(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // دالة تغيير اللغة التي ستستخدمها في صفحة الإعدادات
  static Future<void> setLocale(BuildContext context, Locale newLocale) async {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    await state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;
  static const Color _brandGold = Color(0xFFC6A75E);
  static const Color _brandSurface = Color(0xFF0D1F22);

  @override
  void initState() {
    super.initState();
    _setupPushNotifications();
    _loadStartupLocale();
  }

  // إعداد الإشعارات (FCM) وطلب الصلاحيات المبدئية
  Future<void> _setupPushNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // رفع التوكن للسيرفر لاستهدافه من قِبل الـ Cloud Functions
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String? token = await messaging.getToken();
      if (token != null) {
        await FirebaseDatabase.instance
            .ref()
            .child("users")
            .child(user.uid)
            .update({"fcmToken": token});
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Foreground notification hook for in-app UX handling.
      debugPrint('Got a message whilst in the foreground!');
    });
  }

  // تغيير اللغة وتحديث الواجهة
  Future<void> _loadStartupLocale() async {
    final savedLocaleCode = await LocalePreferences.getSavedLocaleCode();
    if (savedLocaleCode != null && mounted) {
      setState(() {
        _locale = Locale(savedLocaleCode);
      });
      return;
    }

    final deviceLanguageCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final fallbackLanguageCode = switch (deviceLanguageCode) {
      'ar' => 'ar',
      'tr' => 'tr',
      _ => 'en',
    };

    if (!mounted) return;
    setState(() {
      _locale = Locale(fallbackLanguageCode);
    });
    await LocalePreferences.saveLocaleCode(fallbackLanguageCode);
  }

  Future<void> changeLocale(Locale locale) async {
    setState(() {
      _locale = locale;
    });
    await LocalePreferences.saveLocaleCode(locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rêga Taxi',
      debugShowCheckedModeBanner: false,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _locale,
      localeResolutionCallback: (locale, supportedLocales) {
        if (_locale != null) return _locale;
        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return supportedLocales.first;
      },

      theme: ThemeData(
        fontFamily: "Cairo",
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        cardColor: _brandSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: _brandGold),
        ),
        colorScheme: const ColorScheme.dark().copyWith(
          primary: _brandGold,
          secondary: _brandGold,
          surface: _brandSurface,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _brandGold,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: _brandSurface,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _brandGold),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _brandGold, width: 1.8),
          ),
          labelStyle: TextStyle(color: Colors.white70),
        ),
      ),

      home: FirebaseAuth.instance.currentUser == null
          ? const LoginScreen()
          : const HomeScreen(),
    );
  }
}
