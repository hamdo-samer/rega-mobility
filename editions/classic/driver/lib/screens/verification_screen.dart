import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_localizations.dart';
import '../ManageInfo/common_methods.dart';
import '../widgets/loading_dialog.dart';

class VerificationScreen extends StatefulWidget {
  final String name, phone, email, pass;
  final String carModel, carColor, carNumber, carType;

  const VerificationScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.email,
    required this.pass,
    required this.carModel,
    required this.carColor,
    required this.carNumber,
    required this.carType,
  });

  @override
  State<VerificationScreen> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationScreen> {
  File? idCardImage;
  File? licenseImage;
  File? carDocImage;

  final ImagePicker _picker = ImagePicker();
  CommonMethods cMethods = CommonMethods();

  // 1. ط¯ط§ظ„ط© ط§ظ„طھظ‚ط§ط· ط§ظ„طµظˆط± ظ…ظ† ط§ظ„ظƒط§ظ…ظٹط±ط§
  Future<void> pickImage(String type) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 50, // ط¶ط؛ط· ط§ظ„طµظˆط±ط© ظ„طھظ‚ظ„ظٹظ„ ط­ط¬ظ… ط§ظ„ط±ظپط¹
    );

    if (pickedFile != null) {
      setState(() {
        if (type == "id") idCardImage = File(pickedFile.path);
        if (type == "license") licenseImage = File(pickedFile.path);
        if (type == "car") carDocImage = File(pickedFile.path);
      });
    }
  }

  // 2. ط¯ط§ظ„ط© ط±ظپط¹ ط§ظ„طµظˆط±ط© ط¥ظ„ظ‰ Firebase Storage ظˆط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ط±ط§ط¨ط·
  Future<String> uploadImageToStorage(File imageFile, String folderName) async {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    Reference reference = FirebaseStorage.instance.ref().child(folderName).child(fileName);
    UploadTask uploadTask = reference.putFile(imageFile);
    TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  // 3. ط§ظ„ظ…ط­ط±ظƒ ط§ظ„ط±ط¦ظٹط³ظٹ: ط¥ظ†ط´ط§ط، ط§ظ„ط­ط³ط§ط¨ ظˆط­ظپط¸ ط§ظ„ط¨ظٹط§ظ†ط§طھ
  registerNewDriver() async {
    var locale = AppLocalizations.of(context)!;

    // ط¥ط¸ظ‡ط§ط± ظ†ط§ظپط°ط© ط§ظ„طھط­ظ…ظٹظ„ ط§ظ„ظ…طھط±ط¬ظ…ط©
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => LoadingDialog(message: locale.uploading_docs),
    );

    try {
      // ط£. ط¥ظ†ط´ط§ط، ط§ظ„ط­ط³ط§ط¨ ظپظٹ Firebase Auth
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: widget.email,
        password: widget.pass,
      );

      if (userCredential.user != null) {
        String uid = userCredential.user!.uid;

        // ط¨. ط±ظپط¹ ط§ظ„طµظˆط± ط§ظ„ط«ظ„ط§ط« ط¨ط§ظ„طھظˆط§ط²ظٹ
        String idUrl = await uploadImageToStorage(idCardImage!, "drivers_docs/$uid/id");
        String licenseUrl = await uploadImageToStorage(licenseImage!, "drivers_docs/$uid/license");
        String carDocUrl = await uploadImageToStorage(carDocImage!, "drivers_docs/$uid/car_doc");

        // ط¬. طھط¬ظ‡ظٹط² ط®ط±ظٹط·ط© ط§ظ„ط¨ظٹط§ظ†ط§طھ (Data Map)
        DatabaseReference driverRef = FirebaseDatabase.instance.ref().child("drivers").child(uid);

        Map driverData = {
          "id": uid,
          "name": widget.name,
          "phone": widget.phone,
          "email": widget.email,
          "car_model": widget.carModel,
          "car_color": widget.carColor,
          "car_number": widget.carNumber,
          "car_type": widget.carType,
          "id_url": idUrl,
          "license_url": licenseUrl,
          "car_doc_url": carDocUrl,
          "isVerified": false, // ط§ظ„ط­ط³ط§ط¨ ظٹط¨ط¯ط£ ط؛ظٹط± ظ…ظپط¹ظ„ ظ„ظ„ظ…ط±ط§ط¬ط¹ط© ط§ظ„ط¥ط¯ط§ط±ظٹط©
          "status": "offline",
        };

        // ط¯. ط§ظ„ط­ظپط¸ ظپظٹ Realtime Database
        await driverRef.set(driverData);

        if (!mounted) return;
        Navigator.pop(context); // ط¥ط؛ظ„ط§ظ‚ ط§ظ„ظ€ Loading

        // ظ‡ظ€. طھظˆط¬ظٹظ‡ ط§ظ„ط³ط§ط¦ظ‚ ظ„طµظپط­ط© طھط³ط¬ظٹظ„ ط§ظ„ط¯ط®ظˆظ„ ظ…ط¹ ط±ط³ط§ظ„ط© ط§ظ„ط§ظ†طھط¸ط§ط±
        cMethods.displaySnackBar(locale.verification_pending, context);
        
        // ط§ظ„ط¹ظˆط¯ط© ظ„طµظپط­ط© ط§ظ„ط¨ط¯ط§ظٹط© ظˆطھطµظپظٹط± ط§ظ„ظ…ط³ط§ط±ط§طھ
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      cMethods.displaySnackBar(e.toString(), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    var locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1F22),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFC6A75E)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Icon(Icons.verified_user, size: 80, color: Color(0xFFC6A75E)),
                  const SizedBox(height: 10),
                  Text(
                    locale.verification,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC6A75E)),
                  ),
                  const SizedBox(height: 20),
                  Text(locale.uploading_docs, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 30),

                  // ظƒط±ظˆطھ ط§ظ„ط±ظپط¹
                  buildUploadTile(locale.id_card, idCardImage, () => pickImage("id")),
                  buildUploadTile(locale.license, licenseImage, () => pickImage("license")),
                  buildUploadTile(locale.car_doc, carDocImage, () => pickImage("car")),

                  const Spacer(),

                  // ط§ظ„ط²ط± ط§ظ„ظ†ظ‡ط§ط¦ظٹ ظ…ط¹ ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† ظˆط¬ظˆط¯ ط§ظ„طµظˆط±
                  ElevatedButton(
                    onPressed: () {
                      if (idCardImage != null && licenseImage != null && carDocImage != null) {
                        registerNewDriver();
                      } else {
                        cMethods.displaySnackBar(locale.registration_failed, context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC6A75E),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      locale.finish.toUpperCase(),
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildUploadTile(String title, File? imageFile, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: imageFile != null ? const Color(0xFFC6A75E) : Colors.white12),
        ),
        child: Row(
          children: [
            Icon(
              imageFile != null ? Icons.check_circle : Icons.camera_alt,
              color: imageFile != null ? Colors.green : const Color(0xFFC6A75E),
            ),
            const SizedBox(width: 15),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            const Spacer(),
            if (imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.file(imageFile, width: 50, height: 50, fit: BoxFit.cover),
              ),
          ],
        ),
      ),
    );
  }
}
