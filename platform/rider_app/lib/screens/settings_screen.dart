import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:rider_app/brand_colors.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/user_info.dart';
import 'package:rider_app/widgets/snackbar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _picker = ImagePicker();
  XFile? _profilePhotoFile;
  String _profilePhotoUrl = "";
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseDatabase.instance.ref("allUsers/$uid").get();
    final data = snapshot.value is Map ? snapshot.value as Map : {};
    if (!mounted) return;

    setState(() {
      _nameController.text = data["name"]?.toString() ?? nameOfUser;
      _phoneController.text = data["phone"]?.toString() ?? phoneOfUser;
      _emailController.text =
          data["email"]?.toString() ??
          FirebaseAuth.instance.currentUser?.email ??
          emailOfUser;
      _profilePhotoUrl =
          data["profilePhotoUrl"]?.toString() ?? profilePhotoUrlOfUser;
      _loading = false;
    });
  }

  Future<void> _pickProfilePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (image == null || !mounted) return;
    setState(() => _profilePhotoFile = image);
  }

  Future<Map<String, String>?> _uploadProfilePhoto(String uid) async {
    final file = _profilePhotoFile;
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final contentType =
        lookupMimeType(file.name, headerBytes: bytes) ?? "image/jpeg";
    final safeName = file.name.replaceAll(RegExp(r"[^A-Za-z0-9._-]"), "_");
    final storagePath =
        "users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}_$safeName";
    final ref = FirebaseStorage.instance.ref(storagePath);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return {
      "profilePhotoUrl": await ref.getDownloadURL(),
      "profilePhotoStoragePath": storagePath,
    };
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      displaySnackBar(context.tr("name_min"), context);
      return;
    }

    setState(() => _saving = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final photoUpdate = await _uploadProfilePhoto(uid);
      final updates = <String, Object?>{
        "name": name,
        if (photoUpdate != null) ...photoUpdate,
      };
      await FirebaseDatabase.instance.ref("allUsers/$uid").update(updates);

      nameOfUser = name;
      final newPhotoUrl = photoUpdate?["profilePhotoUrl"];
      if (photoUpdate != null) {
        profilePhotoUrlOfUser = newPhotoUrl ?? "";
      }

      if (!mounted) return;
      setState(() {
        _profilePhotoFile = null;
        if (newPhotoUrl != null) {
          _profilePhotoUrl = newPhotoUrl;
        }
      });
      displaySnackBar(context.tr("profile_saved"), context);
    } catch (error, stackTrace) {
      debugPrint("Save rider profile failed: $error");
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        displaySnackBar(context.tr("api_error"), context);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr("settings"))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _pickProfilePhoto,
                    child: Stack(
                      alignment: AlignmentDirectional.bottomEnd,
                      children: [
                        _ProfileAvatar(
                          file: _profilePhotoFile,
                          url: _profilePhotoUrl,
                          initial: _nameController.text.trim().isEmpty
                              ? "R"
                              : _nameController.text.trim()[0].toUpperCase(),
                        ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: SaberPalette.cardGrey,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SaberPalette.goldAccent,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: SaberPalette.goldAccent,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_profilePhotoFile != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _profilePhotoFile!.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SaberPalette.whiteText.withValues(alpha: 0.68),
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                _SettingsField(
                  controller: _nameController,
                  label: context.tr("user_name"),
                  icon: Icons.person_rounded,
                ),
                _SettingsField(
                  controller: _phoneController,
                  label: context.tr("user_phone"),
                  icon: Icons.phone_rounded,
                  readOnly: true,
                ),
                _SettingsField(
                  controller: _emailController,
                  label: context.tr("user_email"),
                  icon: Icons.email_rounded,
                  readOnly: true,
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _saveProfile,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(
                    _saving
                        ? context.tr("loading")
                        : context.tr("save_changes"),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SaberPalette.goldAccent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SettingsField extends StatelessWidget {
  const _SettingsField({
    required this.controller,
    required this.label,
    required this.icon,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        style: TextStyle(
          color: readOnly
              ? SaberPalette.whiteText.withValues(alpha: 0.62)
              : SaberPalette.whiteText,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: SaberPalette.goldAccent),
          filled: true,
          fillColor: SaberPalette.cardGrey,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.file,
    required this.url,
    required this.initial,
  });

  final XFile? file;
  final String url;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final selectedFile = file;
    return CircleAvatar(
      radius: 54,
      backgroundColor: SaberPalette.goldAccent,
      child: ClipOval(
        child: SizedBox(
          width: 108,
          height: 108,
          child: selectedFile != null
              ? FutureBuilder(
                  future: selectedFile.readAsBytes(),
                  builder: (context, snapshot) {
                    final bytes = snapshot.data;
                    if (bytes == null) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.black),
                      );
                    }
                    return Image.memory(bytes, fit: BoxFit.cover);
                  },
                )
              : url.isNotEmpty
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _InitialAvatar(initial: initial),
                )
              : _InitialAvatar(initial: initial),
        ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 32,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
