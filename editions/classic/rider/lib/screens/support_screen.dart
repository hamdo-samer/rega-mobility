import 'package:flutter/material.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:users_app/screens/support_chat_screen.dart'; // المكتبة المسؤولة عن الروابط

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  // دالة لفتح البريد الإلكتروني
  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': 'Support Request'},
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  // دالة لإجراء اتصال هاتفي
  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  // دالة لفتح المحادثة المباشرة (واتساب كمثال)
  // 1. استبدل دالة الواتساب بدالة تفتح شاشة المحادثة المباشرة
  void _openLiveChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (c) => const SupportChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFC6A75E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          locale.supportCenter,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1F22),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFC6A75E).withOpacity(0.3),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.support_agent,
                  size: 64,
                  color: Color(0xFFC6A75E),
                ),
                const SizedBox(height: 16),
                Text(
                  locale.howCanWeHelp,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // بريد الدعم
          _buildContactTile(
            Icons.email,
            locale.emailSupport,
            "contact@example.invalid",
            () => _launchEmail("contact@example.invalid"),
          ),
          const SizedBox(height: 12),

          // رقم الهاتف
          _buildContactTile(
            Icons.phone,
            locale.phoneSupport,
            "+15550100100",
            () => _launchPhone("+15550100100"),
          ),
          const SizedBox(height: 12),

          // المحادثة المباشرة (تم استخدام نص مترجم للحالة)
          // 2. تحديث الـ Widget المسؤول عن المحادثة المباشرة في build
          _buildContactTile(
            Icons.chat_bubble_outline,
            locale.liveChat,
            locale.available247,
            () => _openLiveChat(context), // تعديل هنا
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFC6A75E)),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: onTap, // تفعيل الحدث عند الضغط
      ),
    );
  }
}
