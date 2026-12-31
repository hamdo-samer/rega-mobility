import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:users_app/user_info.dart';
import 'package:users_app/screens/login_screen.dart';
import 'package:users_app/screens/settings_screen.dart';
import 'package:users_app/screens/ride_history_screen.dart';
import 'package:users_app/screens/wallet_screen.dart'; // تأكد من إنشاء هذا الملف
import 'package:users_app/screens/support_screen.dart';
import 'package:users_app/l10n/app_localizations.dart';

class UserDrawer extends StatefulWidget {
  const UserDrawer({super.key});

  @override
  State<UserDrawer> createState() => _UserDrawerState();
}

class _UserDrawerState extends State<UserDrawer> {
  @override
  Widget build(BuildContext context) {
    // تعريف متغير الـ locale للوصول إلى النصوص المترجمة
    final locale = AppLocalizations.of(context)!;

    return SizedBox(
      width: 280, // زيادة العرض قليلاً ليتناسب مع البيانات
      child: Drawer(
        backgroundColor: const Color(0xFF0D1F22),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // --- Header (رأس القائمة) ---
            SizedBox(
              height: 210,
              child: DrawerHeader(
                decoration: const BoxDecoration(color: Colors.black),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // صورة المستخدم المحاطة بإطار ذهبي
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFC6A75E),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: avatarUrlOfUser.isNotEmpty
                            ? Image.network(
                                avatarUrlOfUser,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.white,
                                    ),
                              )
                            : Image.asset(
                                "assets/images/user_avatar.png",
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.white,
                                    ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // اسم المستخدم
                    Text(
                      nameOfUser.isEmpty ? locale.fullName : nameOfUser,
                      style: const TextStyle(
                        color: Color(0xFFC6A75E),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // إيميل المستخدم
                    Text(
                      emailOfUser.isNotEmpty ? emailOfUser : locale.email,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // --- Body (محتوى القائمة) ---

            // 1. المحفظة والرصيد (القسم الجديد)
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: Color(0xFFC6A75E),
              ),
              title: Text(
                locale.wallet, // تأكد من وجود "wallet" في ملفات ARB
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                "Check balance & top up", // يمكن إضافتها للمترجم أيضاً
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const WalletScreen()),
                );
              },
            ),

            // 2. سجل الرحلات
            ListTile(
              leading: const Icon(Icons.history, color: Color(0xFFC6A75E)),
              title: Text(
                locale.history,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const RideHistoryScreen()),
                );
              },
            ),

            // 3. الإعدادات
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFFC6A75E)),
              title: Text(
                locale.settingsTitle,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SettingsScreen()),
                );
              },
            ),

            // 4. مركز الدعم
            ListTile(
              leading: const Icon(
                Icons.support_agent,
                color: Color(0xFFC6A75E),
              ),
              title: Text(
                locale.supportCenter,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const SupportScreen()),
                );
              },
            ),

            const Divider(color: Colors.white10, height: 40),

            // 5. تسجيل الخروج
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: Text(
                locale.logout,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () async {
                // تجنب الـ Dead Code عبر التأكد من صحة التنقل
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (c) => const LoginScreen()),
                  (route) => false, // يمسح كل الشاشات السابقة من الذاكرة
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
