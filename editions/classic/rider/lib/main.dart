import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import 'package:users_app/ManageInfo/manage_info.dart'; 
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
  print("Handling a background message: ${message.messageId}");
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
  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _setupPushNotifications();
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
        await FirebaseDatabase.instance.ref().child("users").child(user.uid).update({
          "fcmToken": token,
        });
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // يمكنك هنا إظهار نافذة داخلية للإشعار إن شِئت
      print('Got a message whilst in the foreground!');
    });
  }

  // تغيير اللغة وتحديث الواجهة
  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rêga Taxi',
      debugShowCheckedModeBanner: false,

      // إعدادات اللغات
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      
      // هنا السر: التطبيق سيتبع لغة الجهاز إذا لم يتم اختيار لغة يدوياً
      locale: _locale, 

      theme: ThemeData(
        fontFamily: "Vazirmatn",
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,

        colorScheme: const ColorScheme.dark().copyWith(
          primary: const Color(0xFFC6A75E),
          secondary: Colors.grey,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D1F22),
            foregroundColor: const Color(0xFFC6A75E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      home: FirebaseAuth.instance.currentUser == null
          ? const LoginScreen()
          : const HomeScreen(),
    );
  }
}