import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart'; // تأكد من صحة مسار الاستيراد

class ProgressDialog extends StatelessWidget {
  final String? message;

  const ProgressDialog({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    // تعريف المترجم للوصول إلى النصوص
    final locale = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: const Color(0xFF0D1F22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        margin: const EdgeInsets.all(16.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF0D1F22),
          borderRadius: BorderRadius.circular(6.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const SizedBox(width: 6.0),
              // مؤشر التحميل باللون الذهبي
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFC6A75E)),
              ),
              const SizedBox(width: 26.0),
              // الرسالة التلقائية حسب اللغة
              Expanded(
                child: Text(
                  // إذا مررت رسالة استخدمها، وإلا استخدم "pleaseWait" من ملفات الترجمة تلقائياً
                  message ?? locale.pleaseWait,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: "Vazirmatn",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}