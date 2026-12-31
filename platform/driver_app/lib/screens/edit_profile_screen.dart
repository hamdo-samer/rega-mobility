import 'package:cloud_functions/cloud_functions.dart';
import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _carModelController = TextEditingController();
  final _carNumberController = TextEditingController();
  final _carColorController = TextEditingController();
  final _picker = ImagePicker();
  final Map<String, XFile> _documentFiles = {};
  XFile? _profilePhotoFile;
  bool _loading = true;
  bool _submitting = false;
  bool _underReview = false;
  String _profilePhotoUrl = '';

  static const _documents = [
    _ReviewDocument(id: 'license', titleKey: 'doc_driver_license'),
    _ReviewDocument(id: 'identity', titleKey: 'doc_identity'),
    _ReviewDocument(
      id: 'vehicle_registration',
      titleKey: 'doc_vehicle_registration',
    ),
    _ReviewDocument(id: 'insurance', titleKey: 'doc_insurance'),
  ];

  @override
  void initState() {
    super.initState();
    _loadDriver();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _carModelController.dispose();
    _carNumberController.dispose();
    _carColorController.dispose();
    super.dispose();
  }

  Future<void> _loadDriver() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseDatabase.instance
        .ref('allDrivers/$uid')
        .get();
    final data = snapshot.value is Map ? snapshot.value as Map : {};
    if (!mounted) return;
    setState(() {
      _nameController.text = data['name']?.toString() ?? '';
      _carModelController.text = data['carModel']?.toString() ?? '';
      _carNumberController.text = data['carNumber']?.toString() ?? '';
      _carColorController.text = data['carColor']?.toString() ?? '';
      _profilePhotoUrl = data['profilePhotoUrl']?.toString() ?? '';
      _underReview = data['isProfileUnderReview'] == true;
      _loading = false;
    });
  }

  Future<void> _pickProfilePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (image == null || !mounted) {
      return;
    }
    setState(() => _profilePhotoFile = image);
  }

  Future<void> _pickDocument(_ReviewDocument document) async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 2200,
    );
    if (image == null || !mounted) {
      return;
    }
    setState(() => _documentFiles[document.id] = image);
  }

  Future<Map<String, String>?> _uploadProfilePhoto(String uid) async {
    final file = _profilePhotoFile;
    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();
    final contentType =
        lookupMimeType(file.name, headerBytes: bytes) ?? 'image/jpeg';
    final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final storagePath =
        'drivers/$uid/profile_${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final ref = FirebaseStorage.instance.ref(storagePath);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return {
      'profilePhotoUrl': await ref.getDownloadURL(),
      'profilePhotoStoragePath': storagePath,
    };
  }

  Future<Map<String, dynamic>> _uploadDocumentUpdates(String uid) async {
    final updates = <String, dynamic>{};

    for (final entry in _documentFiles.entries) {
      final bytes = await entry.value.readAsBytes();
      final contentType =
          lookupMimeType(entry.value.name, headerBytes: bytes) ?? 'image/jpeg';
      final safeName = entry.value.name.replaceAll(
        RegExp(r'[^A-Za-z0-9._-]'),
        '_',
      );
      final storagePath =
          'driver_documents/$uid/${entry.key}/pending_${DateTime.now().millisecondsSinceEpoch}_$safeName';
      final ref = FirebaseStorage.instance.ref(storagePath);
      await ref.putData(bytes, SettableMetadata(contentType: contentType));
      updates[entry.key] = {
        'type': entry.key,
        'status': 'pending',
        'storagePath': storagePath,
        'downloadUrl': await ref.getDownloadURL(),
      };
    }

    return updates;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final profilePhotoUpdate = await _uploadProfilePhoto(uid);
      final documentUpdates = await _uploadDocumentUpdates(uid);
      final hasDocumentUpdates = documentUpdates.isNotEmpty;
      await FirebaseFunctions.instanceFor(region: 'europe-west1')
          .httpsCallable('submitDriverProfileUpdate')
          .call({
            'name': _nameController.text.trim(),
            'carModel': _carModelController.text.trim(),
            'carNumber': _carNumberController.text.trim(),
            'carColor': _carColorController.text.trim(),
            if (profilePhotoUpdate != null) ...profilePhotoUpdate,
            if (documentUpdates.isNotEmpty) 'documentUpdates': documentUpdates,
          })
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;
      setState(() {
        _underReview = hasDocumentUpdates;
        if (profilePhotoUpdate != null) {
          _profilePhotoUrl = profilePhotoUpdate['profilePhotoUrl'] ?? '';
        }
        _profilePhotoFile = null;
        _documentFiles.clear();
      });
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: SaberPalette.cardGrey,
          title: Text(
            context.tr('profile_update_dialog_title'),
            style: const TextStyle(color: SaberPalette.goldAccent),
          ),
          content: Text(
            context.tr('profile_update_dialog_message'),
            style: const TextStyle(color: SaberPalette.whiteText, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('ok')),
            ),
          ],
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Submit driver profile update failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('api_error'))));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('edit_profile_title'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_underReview)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SaberPalette.goldAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: SaberPalette.goldAccent),
                        ),
                        child: Text(
                          context.tr('profile_under_review'),
                          style: const TextStyle(
                            color: SaberPalette.goldAccent,
                          ),
                        ),
                      ),
                    _ProfilePhotoPicker(
                      currentUrl: _profilePhotoUrl,
                      selectedFileName: _profilePhotoFile?.name,
                      onTap: _pickProfilePhoto,
                    ),
                    const SizedBox(height: 20),
                    _Field(
                      controller: _nameController,
                      label: context.tr('driver_name_label'),
                    ),
                    _Field(
                      controller: _carModelController,
                      label: context.tr('car_model_label'),
                    ),
                    _Field(
                      controller: _carNumberController,
                      label: context.tr('plate_number'),
                    ),
                    _Field(
                      controller: _carColorController,
                      label: context.tr('car_color_label'),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.tr('replace_documents_for_review'),
                        style: const TextStyle(
                          color: SaberPalette.goldAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final document in _documents)
                      _DocumentReviewTile(
                        title: context.tr(document.titleKey),
                        selectedFileName: _documentFiles[document.id]?.name,
                        onTap: () => _pickDocument(document),
                      ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SaberPalette.goldAccent,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: Text(
                        _submitting
                            ? context.tr('submitting')
                            : context.tr('send_for_review'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ProfilePhotoPicker extends StatelessWidget {
  const _ProfilePhotoPicker({
    required this.currentUrl,
    required this.selectedFileName,
    required this.onTap,
  });

  final String currentUrl;
  final String? selectedFileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SaberPalette.cardGrey,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: SaberPalette.goldAccent.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: SaberPalette.goldAccent,
              backgroundImage: currentUrl.isNotEmpty
                  ? NetworkImage(currentUrl)
                  : null,
              child: currentUrl.isEmpty
                  ? const Icon(
                      Icons.person_rounded,
                      color: Colors.black,
                      size: 36,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('profile_photo'),
                    style: const TextStyle(
                      color: SaberPalette.whiteText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedFileName ?? context.tr('choose_profile_photo'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SaberPalette.whiteText.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.upload_rounded, color: SaberPalette.goldAccent),
          ],
        ),
      ),
    );
  }
}

class _DocumentReviewTile extends StatelessWidget {
  const _DocumentReviewTile({
    required this.title,
    required this.selectedFileName,
    required this.onTap,
  });

  final String title;
  final String? selectedFileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.20),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(
          Icons.description_rounded,
          color: SaberPalette.goldAccent,
        ),
        title: Text(
          title,
          style: const TextStyle(color: SaberPalette.whiteText),
        ),
        subtitle: Text(
          selectedFileName ?? context.tr('choose_new_document'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: SaberPalette.whiteText.withValues(alpha: 0.62),
          ),
        ),
        trailing: const Icon(
          Icons.upload_file_rounded,
          color: SaberPalette.goldAccent,
        ),
      ),
    );
  }
}

class _ReviewDocument {
  const _ReviewDocument({required this.id, required this.titleKey});

  final String id;
  final String titleKey;
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: SaberPalette.whiteText),
        validator: (value) => value == null || value.trim().isEmpty
            ? context.tr('required')
            : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: SaberPalette.cardGrey,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
