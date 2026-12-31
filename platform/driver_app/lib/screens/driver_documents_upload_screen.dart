import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/screens/login_screen.dart';
import 'package:driver_app/widgets/loading_dialog.dart';
import 'package:driver_app/widgets/saber_auth_background.dart';
import 'package:driver_app/widgets/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

class DriverDocumentsUploadScreen extends StatefulWidget {
  const DriverDocumentsUploadScreen({super.key, required this.driverId});

  final String driverId;

  @override
  State<DriverDocumentsUploadScreen> createState() =>
      _DriverDocumentsUploadScreenState();
}

class _DriverDocumentsUploadScreenState
    extends State<DriverDocumentsUploadScreen> {
  final picker = ImagePicker();
  final uploadedDocs = <String>{};
  bool loading = true;

  static const requiredDocuments = [
    _DriverDocumentType(
      id: 'license',
      titleKey: 'doc_driver_license',
      subtitleKey: 'doc_driver_license_subtitle',
      icon: Icons.badge_outlined,
      required: true,
    ),
    _DriverDocumentType(
      id: 'identity',
      titleKey: 'doc_identity',
      subtitleKey: 'doc_identity_subtitle',
      icon: Icons.account_box_outlined,
      required: true,
    ),
    _DriverDocumentType(
      id: 'vehicle_registration',
      titleKey: 'doc_vehicle_registration',
      subtitleKey: 'doc_vehicle_registration_subtitle',
      icon: Icons.directions_car_filled_outlined,
      required: true,
    ),
    _DriverDocumentType(
      id: 'insurance',
      titleKey: 'doc_insurance',
      subtitleKey: 'doc_insurance_subtitle',
      icon: Icons.verified_user_outlined,
      required: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadUploadedDocuments();
  }

  Future<void> loadUploadedDocuments() async {
    final snapshot = await FirebaseDatabase.instance
        .ref()
        .child('driver_documents')
        .child(widget.driverId)
        .get();

    final value = snapshot.value;
    if (value is Map) {
      uploadedDocs
        ..clear()
        ..addAll(value.keys.map((key) => key.toString()));
    }

    if (!mounted) return;
    setState(() {
      loading = false;
    });
  }

  bool get requiredDocumentsUploaded {
    return requiredDocuments
        .where((doc) => doc.required)
        .every((doc) => uploadedDocs.contains(doc.id));
  }

  Future<void> pickAndUpload(_DriverDocumentType document) async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 2200,
    );
    if (image == null) return;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      final bytes = await image.readAsBytes();
      final contentType =
          lookupMimeType(image.name, headerBytes: bytes) ?? 'image/jpeg';
      final safeName = image.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$safeName';
      final storagePath =
          'driver_documents/${widget.driverId}/${document.id}/$fileName';
      final storageRef = FirebaseStorage.instance.ref(storagePath);

      await storageRef.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      final downloadUrl = await storageRef.getDownloadURL();

      await FirebaseDatabase.instance
          .ref()
          .child('driver_documents')
          .child(widget.driverId)
          .child(document.id)
          .set({
            'type': document.id,
            'status': 'pending',
            'storagePath': storagePath,
            'downloadUrl': downloadUrl,
            'uploadedAt': ServerValue.timestamp,
          });

      uploadedDocs.add(document.id);

      if (!mounted) return;
      Navigator.pop(context);
      setState(() {});
      displaySnackBar(context.tr('document_uploaded'), context);
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      displaySnackBar(context.tr('driver_save_failed'), context);
    }
  }

  Future<void> finishAndSignOut() async {
    if (!requiredDocumentsUploaded) {
      displaySnackBar(context.tr('documents_missing'), context);
      return;
    }

    final draftRef = FirebaseDatabase.instance
        .ref()
        .child('driverSignupDrafts')
        .child(widget.driverId);
    final draftSnapshot = await draftRef.get();
    final draftValue = draftSnapshot.value;
    if (draftValue is! Map) {
      if (!mounted) return;
      displaySnackBar(context.tr('driver_save_failed'), context);
      return;
    }

    final driverInfo = Map<String, dynamic>.from(draftValue);
    driverInfo.addAll({
      'status': 'pending',
      'verificationStatus': 'pending',
      'documentsUploaded': true,
      'submittedAt': ServerValue.timestamp,
    });

    await FirebaseDatabase.instance.ref().update({
      'allDrivers/${widget.driverId}': driverInfo,
      'driverSignupDrafts/${widget.driverId}': null,
    });

    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
    displaySnackBar(context.tr('documents_submitted'), context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SaberAuthBackground(
        child: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    children: [
                      Text(
                        context.tr('driver_documents_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SaberPalette.whiteText,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'MontserratBold',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('driver_documents_subtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SaberPalette.whiteText,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: ListView.separated(
                          itemCount: requiredDocuments.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final document = requiredDocuments[index];
                            final uploaded = uploadedDocs.contains(document.id);
                            return _DocumentUploadTile(
                              document: document,
                              uploaded: uploaded,
                              onTap: () => pickAndUpload(document),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: finishAndSignOut,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SaberPalette.goldAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            context.tr('submit_for_review'),
                            style: const TextStyle(
                              fontFamily: 'MontserratBold',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _DocumentUploadTile extends StatelessWidget {
  const _DocumentUploadTile({
    required this.document,
    required this.uploaded,
    required this.onTap,
  });

  final _DriverDocumentType document;
  final bool uploaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = context.tr(document.subtitleKey);
    return Material(
      color: SaberPalette.cardGrey,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(document.icon, color: SaberPalette.goldAccent, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(document.titleKey),
                      style: const TextStyle(
                        color: SaberPalette.whiteText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      document.required
                          ? subtitle
                          : '$subtitle (${context.tr('optional')})',
                      style: TextStyle(
                        color: SaberPalette.whiteText.withValues(alpha: 0.76),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                uploaded ? Icons.check_circle : Icons.upload_file,
                color: uploaded ? Colors.greenAccent : SaberPalette.goldAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverDocumentType {
  const _DriverDocumentType({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.required,
  });

  final String id;
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final bool required;
}
