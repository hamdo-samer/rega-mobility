import 'package:driver_app/driver_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/direction_details.dart';
import '../models/driver_model.dart';

class HelperFunctions {
  Future<String> retrieveDriverData() async {
    String status = "";
    final DatabaseReference usersReference = FirebaseDatabase.instance
        .ref()
        .child("allDrivers")
        .child(FirebaseAuth.instance.currentUser!.uid);

    final onValue = await usersReference.once().timeout(
      const Duration(seconds: 12),
    );
    final riderSnapshot = await FirebaseDatabase.instance
        .ref()
        .child("allUsers")
        .child(FirebaseAuth.instance.currentUser!.uid)
        .once()
        .timeout(const Duration(seconds: 12));

    if (onValue.snapshot.value != null &&
        riderSnapshot.snapshot.value == null) {
      final driver = DriverModel.fromSnapshotValue(
        onValue.snapshot.value,
        id: FirebaseAuth.instance.currentUser!.uid,
      );
      nameOfDriver = driver.name;
      phoneOfDriver = driver.phone;
      carType = driver.carType;
      carColor = driver.carColor;
      carModel = driver.carModel;
      carNumber = driver.carNumber;
      driverAccountStatus = driver.status;

      status = "success";
    } else {
      status = "error";
    }

    return status;
  }

  String? fareAmountCalculation(
    DirectionDetails directionDetails,
    String carType,
  ) {
    final double perKmCharges = 0.8;
    final double perMinuteCharges = 0.5;
    final double baseFareCharges = 2.5;

    final double traveledDistanceFareAmount =
        (directionDetails.distanceValue! / 1000) * perKmCharges;
    final double durationSpendFareAmount =
        (directionDetails.durationValue! / 60) * perMinuteCharges;

    if (carType == "CarX") {
      final double totalFareAmount =
          (traveledDistanceFareAmount +
          durationSpendFareAmount +
          baseFareCharges);
      return totalFareAmount.toStringAsFixed(1);
    } else if (carType == "CarXL") {
      final double totalFareAmount =
          (traveledDistanceFareAmount +
              durationSpendFareAmount +
              baseFareCharges) *
          2;
      return totalFareAmount.toStringAsFixed(1);
    } else if (carType == "CarSUV") {
      final double totalFareAmount =
          (traveledDistanceFareAmount +
              durationSpendFareAmount +
              baseFareCharges) *
          3;
      return totalFareAmount.toStringAsFixed(1);
    } else if (carType == "SportsCar") {
      final double totalFareAmount =
          (traveledDistanceFareAmount +
              durationSpendFareAmount +
              baseFareCharges) *
          5;
      return totalFareAmount.toStringAsFixed(1);
    }

    return null;
  }

  Future<void> dialPhoneNumber(String phoneNumber) async {
    final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);

    debugPrint("Checking dialer support for: $telUri");

    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch dialer for $phoneNumber");
    }
  }
}
