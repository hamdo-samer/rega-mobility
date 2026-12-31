import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

// ملفات المشروع
import 'support_chat_screen.dart';
import 'wallet_screen.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:rega_driver_app/screens/login_screen.dart';
import 'package:rega_driver_app/main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<dynamic, dynamic>? driverInfo;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    _fetchDriverInfo();
  }

  void _fetchDriverInfo() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // استماع مباشر للتغييرات في عقدة السائق
    FirebaseDatabase.instance.ref().child("drivers").child(user.uid).onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        setState(() {
          final dynamic data = event.snapshot.value;
          if (data is Map) {
            driverInfo = data;
          }
        });
      }
    });
  }

  // ✅ تحديث الصورة الشخصية
  Future<void> _updateProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (image != null) {
      setState(() => isUploading = true);
      try {
        String uid = FirebaseAuth.instance.currentUser!.uid;
        Reference ref = FirebaseStorage.instance.ref().child("profileImages").child("$uid.jpg");
        await ref.putFile(File(image.path));
        String downloadUrl = await ref.getDownloadURL();

        // التحديث في الجذر مباشرة كما في بياناتك
        await FirebaseDatabase.instance.ref().child("drivers").child(uid).update({
          "user_image": downloadUrl,
        });
      } catch (e) {
        debugPrint("Upload Error: $e");
      } finally {
        if (mounted) setState(() => isUploading = false);
      }
    }
  }

  // ✅ جلب القيم بمطابقة تامة لمسميات الفايربيز التي أرفقتها
  String _getValue(String key) {
    if (driverInfo == null) return "---";
    // يتم تحويل كل قيمة إلى نص (String) لضمان عدم حدوث خطأ في النوع
    return driverInfo![key]?.toString() ?? "---";
  }

  String getCarTypeTranslated(String? type, AppLocalizations locale) {
    if (type == null || type == "---") return "---";
    String t = type.toLowerCase();
    if (t.contains("car-x") || t.contains("economy")) return locale.car_x;
    if (t.contains("car_xl")) return locale.car_xl;
    if (t.contains("car_suv")) return locale.car_suv;
    if (t.contains("sports")) return locale.sports;
    return type; 
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    
    if (driverInfo == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Color(0xFFC6A75E))),
      );
    }

    // مطابقة حقل التحقق وحقل الصورة من بياناتك
    bool isVerified = (driverInfo?["isVerified"] == true || driverInfo?["isVerified"]?.toString() == "true");
    String profileImageUrl = driverInfo?["user_image"]?.toString() ?? "";

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(locale.profile, style: const TextStyle(color: Color(0xFFC6A75E))),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [_buildLanguagePicker(locale)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileHeader(profileImageUrl, isVerified, locale),
            const SizedBox(height: 25),

            // معلومات الحساب (مسميات مطابقة: name, email, phone)
            _buildInfoCard(
              title: locale.account_info,
              icon: Icons.person_outline,
              children: [
                _buildInfoRow(Icons.person, locale.name, _getValue("name")),
                _buildInfoRow(Icons.email, locale.email_label, _getValue("email")),
                _buildInfoRow(Icons.phone, locale.phone_label, _getValue("phone")),
              ],
            ),
            const SizedBox(height: 20),

            // بيانات السيارة (مسميات مطابقة: car_model, car_color, car_number, car_type)
            _buildInfoCard(
              title: locale.car_info,
              icon: Icons.directions_car,
              children: [
                _buildInfoRow(Icons.model_training, locale.carModel, _getValue("car_model")),
                _buildInfoRow(Icons.color_lens, locale.carColor, _getValue("car_color")),
                _buildInfoRow(Icons.numbers, locale.carNumber, _getValue("car_number")),
                _buildInfoRow(Icons.category, locale.carType, getCarTypeTranslated(_getValue("car_type"), locale)),
              ],
            ),
            const SizedBox(height: 20),

            _buildInfoCard(
              title: locale.wallet,
              icon: Icons.account_balance_wallet_outlined,
              children: [
                _buildSupportTile(icon: Icons.payments_outlined, title: locale.view_wallet, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const WalletScreen()))),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoCard(
              title: locale.support_center,
              icon: Icons.support_agent,
              children: [
                _buildSupportTile(icon: Icons.chat_outlined, title: locale.live_chat, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SupportChatScreen()))),
                _buildSupportTile(icon: Icons.phone_outlined, title: locale.call_us, onTap: _makePhoneCall),
                _buildSupportTile(icon: Icons.email_outlined, title: locale.email_us, onTap: _sendEmail),
              ],
            ),
            const SizedBox(height: 30),
            _buildLogoutButton(locale),
          ],
        ),
      ),
    );
  }

  // --- Widgets المساعدة ---

  Widget _buildProfileHeader(String imageUrl, bool isVerified, AppLocalizations locale) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF0D1F22), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.3))),
      child: Column(
        children: [
          GestureDetector(
            onTap: isUploading ? null : _updateProfileImage,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: const Color(0xFFC6A75E),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: Colors.black,
                    child: isUploading 
                      ? const CircularProgressIndicator(color: Color(0xFFC6A75E))
                      : ClipOval(
                          child: imageUrl.isNotEmpty 
                            ? CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover, width: 104, height: 104, errorWidget: (c,u,e)=> const Icon(Icons.person, size: 50, color: Colors.white24)) 
                            : const Icon(Icons.person, size: 50, color: Colors.white24)
                        ),
                  ),
                ),
                Positioned(bottom: 0, right: 0, child: CircleAvatar(backgroundColor: const Color(0xFFC6A75E), radius: 16, child: const Icon(Icons.camera_alt, size: 16, color: Colors.black))),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Text(_getValue("name"), style: const TextStyle(color: Color(0xFFC6A75E), fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge(icon: Icons.star, text: driverInfo?["ratings"]?.toString() ?? "5.0", color: const Color(0xFFC6A75E)),
              const SizedBox(width: 15),
              _buildBadge(icon: isVerified ? Icons.verified : Icons.history, text: isVerified ? locale.verification : locale.pending, color: isVerified ? Colors.green : Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF0D1F22), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)), child: Column(children: [Row(children: [Icon(icon, color: const Color(0xFFC6A75E), size: 20), const SizedBox(width: 10), Text(title, style: const TextStyle(color: Color(0xFFC6A75E), fontWeight: FontWeight.bold))]), const Divider(color: Colors.white10, height: 25), ...children]));
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Icon(icon, color: Colors.white38, size: 18), const SizedBox(width: 12), Expanded(child: Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13))), Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500))]));
  }

  Widget _buildSupportTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(onTap: onTap, contentPadding: EdgeInsets.zero, leading: Icon(icon, color: const Color(0xFFC6A75E), size: 22), title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 12));
  }

  Widget _buildBadge({required IconData icon, required String text, required Color color}) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.4))), child: Row(children: [Icon(icon, color: color, size: 14), const SizedBox(width: 5), Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold))]));
  }

  Widget _buildLanguagePicker(AppLocalizations locale) {
    return Theme(
      data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(surface: Color(0xFF0D1F22))),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.language, color: Color(0xFFC6A75E)),
        onSelected: (code) => MyApp.setLocale(context, Locale(code)),
        itemBuilder: (context) => [
          PopupMenuItem(value: 'ar', child: Text(locale.settingsLanguageArabic, style: const TextStyle(color: Color(0xFFC6A75E)))),
          PopupMenuItem(value: 'en', child: Text(locale.settingsLanguageEnglish, style: const TextStyle(color: Color(0xFFC6A75E)))),
          PopupMenuItem(value: 'tr', child: Text(locale.settingsLanguageTurkish, style: const TextStyle(color: Color(0xFFC6A75E)))),
        ],
      ),
    );
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginScreen()), (route) => false);
  }

  void _makePhoneCall() async {
    final Uri url = Uri(scheme: 'tel', path: '+15550100100');
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  void _sendEmail() async {
    final locale = AppLocalizations.of(context)!;
    final Uri url = Uri(scheme: 'mailto', path: 'contact@example.invalid', queryParameters: {'subject': locale.support_center});
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  Widget _buildLogoutButton(AppLocalizations locale) {
    return SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: _logout, child: Text(locale.logout, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))));
  }
}