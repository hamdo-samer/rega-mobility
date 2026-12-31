import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart'; // استدعاء ملفات الترجمة المولدة

class CommonMethods {
  
  // دالة التحقق من الإنترنت مع مراعاة لغة المستخدم
  Future<void> checkConnectivity(BuildContext context) async {
    var connectionResult = await Connectivity().checkConnectivity();
    
    if (!connectionResult.contains(ConnectivityResult.mobile) && 
        !connectionResult.contains(ConnectivityResult.wifi)) {
      
      if (!context.mounted) return;

      // استخدام الترجمة بدلاً من النص الثابت
      // تأكد من وجود مفتاح 'no_internet' في ملفات الـ .arb الخاصة بك
      String message = AppLocalizations.of(context)!.no_internet; 
      
      displaySnackBar(message, context);
    }
  }

  // عرض السناك بار
  void displaySnackBar(String messageText, BuildContext context) {
    var snackBar = SnackBar(
      content: Text(
        messageText, 
        style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'), // استخدام خط يدعم العربية
      ),
      backgroundColor: Colors.redAccent,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}