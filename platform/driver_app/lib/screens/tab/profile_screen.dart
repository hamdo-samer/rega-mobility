import 'package:driver_app/driver_info.dart';
import 'package:driver_app/screens/edit_profile_screen.dart';
import 'package:driver_app/screens/login_screen.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/widgets/language_selector.dart';
import 'package:driver_app/models/driver_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../../brand_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController carController = TextEditingController();

  void setValuesToTextControllers() {
    setState(() {
      nameController.text = nameOfDriver;
      carController.text = "$carType | $carNumber - $carModel";
    });
  }

  @override
  void initState() {
    super.initState();

    setValuesToTextControllers();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance.ref('allDrivers/$uid').onValue,
        builder: (context, snapshot) {
          final driver = DriverModel.fromSnapshotValue(
            snapshot.data?.snapshot.value,
            id: uid,
          );
          final rawData = snapshot.data?.snapshot.value;
          final data = rawData is Map ? rawData : {};
          final profilePhotoUrl = driver.profilePhotoUrl;
          final underReview = data['isProfileUnderReview'] == true;
          final driverName = driver.name.isNotEmpty
              ? driver.name
              : nameOfDriver;
          final driverCarType = driver.carType.isNotEmpty
              ? driver.carType
              : carType;
          final driverCarNumber = driver.carNumber.isNotEmpty
              ? driver.carNumber
              : carNumber;
          final driverCarModel = driver.carModel.isNotEmpty
              ? driver.carModel
              : carModel;
          final driverCarColor = driver.carColor.isNotEmpty
              ? driver.carColor
              : carColor;
          final carText = "$driverCarType | $driverCarNumber - $driverCarModel";

          if (nameController.text != driverName) {
            nameController.text = driverName;
            nameOfDriver = driverName;
          }
          if (carController.text != carText) {
            carController.text = carText;
            carType = driverCarType;
            carNumber = driverCarNumber;
            carModel = driverCarModel;
            carColor = driverCarColor;
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 26),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 181,
                    height: 181,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          SaberPalette.goldAccent,
                          Color(0xFF151515),
                          SaberPalette.cardGrey,
                        ],
                      ),
                      border: Border.all(
                        color: SaberPalette.goldAccent,
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: profilePhotoUrl.isNotEmpty
                          ? Image.network(
                              profilePhotoUrl,
                              width: 181,
                              height: 181,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.person_rounded,
                                color: Colors.black,
                                size: 82,
                              ),
                            )
                          : const Icon(
                              Icons.person_rounded,
                              color: Colors.black,
                              size: 82,
                            ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  if (underReview) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: SaberPalette.goldAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SaberPalette.goldAccent),
                        ),
                        child: Text(
                          context.tr('profile_under_review'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: SaberPalette.goldAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  Padding(
                    padding: const EdgeInsets.only(
                      left: 25.0,
                      right: 25.0,
                      top: 8,
                    ),
                    child: TextField(
                      controller: nameController,
                      textAlign: TextAlign.center,
                      enabled: false,
                      style: const TextStyle(
                        fontSize: 18,
                        color: SaberPalette.whiteText,
                      ),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: SaberPalette.cardGrey,
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: SaberPalette.goldAccent,
                            width: 2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.person,
                          color: SaberPalette.goldAccent,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.only(
                      left: 25.0,
                      right: 25.0,
                      top: 4,
                    ),
                    child: TextField(
                      controller: carController,
                      textAlign: TextAlign.center,
                      enabled: false,
                      style: const TextStyle(
                        fontSize: 18,
                        color: SaberPalette.whiteText,
                      ),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: SaberPalette.cardGrey,
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: SaberPalette.goldAccent,
                            width: 2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.drive_eta_rounded,
                          color: SaberPalette.goldAccent,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  const LanguageSelector(),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.manage_accounts_rounded),
                    label: Text(context.tr('edit_data_for_review')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SaberPalette.goldAccent,
                      side: const BorderSide(color: SaberPalette.goldAccent),
                    ),
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      if (!context.mounted) return;

                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (c) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SaberPalette.goldAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 80,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(
                          color: SaberPalette.goldAccent,
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Text(
                      context.tr('logout'),
                      style: const TextStyle(color: Colors.black, fontSize: 24),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
