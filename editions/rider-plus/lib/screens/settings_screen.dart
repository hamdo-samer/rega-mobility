import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/main.dart';
import 'package:users_app/user_info.dart';
import 'package:users_app/widgets/dialogs/progress_dialog.dart';
import 'package:users_app/helper/snackbar.dart';

import 'package:firebase_core/firebase_core.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: nameOfUser);
    _phoneController = TextEditingController(text: phoneOfUser);
    _emailController = TextEditingController(text: emailOfUser);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // --- دالة اختيار ورفع الصورة الشخصية ---
  Future<void> _pickAndUploadAvatar() async {
    final locale = AppLocalizations.of(context)!;
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (file == null || !mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ProgressDialog(),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) Navigator.pop(context);
        return;
      }

      // 1. الرفع إلى Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('avatars')
          .child('${user.uid}.jpg');

      final bytes = await file.readAsBytes();
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));

      final url = await ref.getDownloadURL();

      // 2. تحديث الرابط في Realtime Database فقط
      await FirebaseDatabase.instance
          .ref()
          .child('users')
          .child(user.uid)
          .update({'avatarUrl': url});

      // تحديث المتغير العالمي والواجهة
      avatarUrlOfUser = url;

      if (!mounted) return;
      Navigator.pop(context); // إغلاق الديالوج
      setState(() {});
      displaySnackBar(locale.profileUpdated, context);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      displaySnackBar(locale.errorDefault, context);
    }
  }

  // --- دالة حفظ بيانات الملف الشخصي ---
  // --- داخل ملف settings_screen.dart ---
  Future<void> _saveProfile() async {
    final locale = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ProgressDialog(),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 1. استخدام الرابط المباشر للسيرفر (بلجيكا) لضمان الحفظ
      DatabaseReference userRef = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: "https://demo-ride-local-default-rtdb.firebaseio.com/",
      ).ref().child('users').child(user.uid);

      await userRef.update({'name': name, 'phone': phone, 'email': email});

      // 2. تحديث المتغيرات العالمية في التطبيق فوراً
      nameOfUser = name;
      phoneOfUser = phone;
      emailOfUser = email;

      if (!mounted) return;
      Navigator.pop(context); // إغلاق التحميل
      setState(() {}); // تحديث الواجهة
      displaySnackBar(locale.profileUpdated, context);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      displaySnackBar(locale.errorDefault, context);
    }
  }

  void _showLanguageSheet(AppLocalizations locale) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.settingsLanguage,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _langTile(locale.settingsLanguageArabic, 'ar', ctx),
                _langTile(locale.settingsLanguageEnglish, 'en', ctx),
                _langTile(locale.settingsLanguageTurkish, 'tr', ctx),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _langTile(String label, String code, BuildContext ctx) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFFC6A75E)),
      onTap: () async {
        await MyApp.setLocale(context, Locale(code));
        if (!mounted) return;
        Navigator.pop(ctx);
      },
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
          locale.settingsTitle,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
            fontFamily: 'Vazirmatn',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickAndUploadAvatar,
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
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
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person,
                                size: 48,
                                color: Color(0xFFC6A75E),
                              ),
                            )
                          : Image.asset(
                              'assets/images/user_avatar.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person,
                                size: 48,
                                color: Color(0xFFC6A75E),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFC6A75E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              locale.settingsChangePhoto,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          const SizedBox(height: 32),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.fullName,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(locale.fullName),
                  validator: (v) {
                    if (v == null || v.trim().length < 6) {
                      return locale.errorName;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  locale.phoneNumber,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(locale.phoneNumber),
                  validator: (v) {
                    if (v == null || v.trim().length < 8) {
                      return locale.errorPhone;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  locale.email,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  enabled:
                      false, // لا يفضل تغيير الإيميل يدوياً لضمان استقرار Auth
                  style: const TextStyle(color: Colors.white38),
                  decoration: _inputDecoration(locale.email),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC6A75E),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _saveProfile,
              child: Text(
                locale.settingsSaveProfile,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Vazirmatn',
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.language, color: Color(0xFFC6A75E)),
            title: Text(
              locale.settingsLanguage,
              style: const TextStyle(color: Colors.white),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white54),
            onTap: () => _showLanguageSheet(locale),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFC6A75E)),
      filled: true,
      fillColor: const Color(0xFF0D1F22),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC6A75E)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC6A75E), width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white12),
      ),
    );
  }
}
