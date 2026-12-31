import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class CommonMethods {
  
  // 1. دالة فحص الاتصال بالإنترنت
  Future<void> checkConnectivity(BuildContext context) async {
    var connectionResult = await Connectivity().checkConnectivity();
    
    // إذا لم يكن هناك إنترنت (ليست واي فاي ولا بيانات جوال)
    if (!connectionResult.contains(ConnectivityResult.mobile) && 
        !connectionResult.contains(ConnectivityResult.wifi)) {
      
      if (!context.mounted) return;
      var locale = AppLocalizations.of(context)!;
      displaySnackBar(locale.no_internet, context); // رسالة لا يوجد إنترنت من ملفات اللغة
    }
  }

  // 2. دالة إظهار رسائل التنبيه (SnackBar) بتصميم متناسق
  displaySnackBar(String message, BuildContext context) {
    var snackBar = SnackBar(
      content: Text(
        message,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color(0xFFC6A75E), // اللون الذهبي ليتناسب مع التصميم
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 3),
    );
    
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}