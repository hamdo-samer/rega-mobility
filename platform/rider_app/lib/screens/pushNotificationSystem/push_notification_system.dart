import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/manageInfo/manage_info.dart';
import 'package:rider_app/user_info.dart';

class PushNotificationSystem {
  static bool _tokenRefreshListenerStarted = false;

  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future<String?> saveFCMToken() async {
    try {
      debugPrint("REGA RIDER FCM TOKEN: saveFCMToken called");

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        debugPrint("REGA RIDER FCM TOKEN: no signed-in user");
        return null;
      }

      debugPrint(
        "REGA RIDER FCM TOKEN: requesting token for ${currentUser.uid}",
      );

      final recognitionTokenForDevice = await messaging.getToken().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          debugPrint("REGA RIDER FCM TOKEN: getToken timed out");
          return null;
        },
      );

      if (recognitionTokenForDevice == null ||
          recognitionTokenForDevice.isEmpty) {
        debugPrint("REGA RIDER FCM TOKEN: token is null or empty");
        return recognitionTokenForDevice;
      }

      debugPrint("REGA RIDER FCM TOKEN: $recognitionTokenForDevice");

      final tokenRef = FirebaseDatabase.instance
          .ref()
          .child("allUsers")
          .child(currentUser.uid)
          .child("fcmToken");

      await tokenRef.set(recognitionTokenForDevice);
      debugPrint("REGA RIDER FCM TOKEN: saved to database");
      await messaging.subscribeToTopic("allUsers");
      debugPrint("REGA RIDER FCM TOKEN: subscribed to allUsers");
      _listenForTokenRefresh();

      return recognitionTokenForDevice;
    } catch (error) {
      debugPrint("REGA RIDER FCM TOKEN ERROR: $error");
      return null;
    }
  }

  void _listenForTokenRefresh() {
    if (_tokenRefreshListenerStarted) {
      return;
    }

    _tokenRefreshListenerStarted = true;
    messaging.onTokenRefresh
        .listen((refreshedToken) async {
          debugPrint("REGA RIDER FCM TOKEN REFRESHED: $refreshedToken");

          final currentUser = FirebaseAuth.instance.currentUser;
          if (currentUser == null) {
            return;
          }

          await FirebaseDatabase.instance
              .ref()
              .child("allUsers")
              .child(currentUser.uid)
              .child("fcmToken")
              .set(refreshedToken);
        })
        .onError((error) {
          debugPrint("REGA RIDER FCM TOKEN REFRESH ERROR: $error");
        });
  }

  static Future<void> sendNotificationToChosenDriver(
    String deviceRecognitionToken,
    BuildContext context,
    String rideID, {
    String? driverId,
  }) async {
    final manageInfo = Provider.of<ManageInfo>(context, listen: false);
    final dropOffDestinationAddress =
        manageInfo.destinationDropOff?.placeName.toString() ?? '';
    final pickUpAddress = manageInfo.pickUp?.placeName.toString() ?? '';

    try {
      final callable = FirebaseFunctions.instanceFor(
        region: 'europe-west1',
      ).httpsCallable('sendRideNotification');

      await callable.call(<String, dynamic>{
        'rideId': rideID,
        'driverId': driverId,
        'driverToken': deviceRecognitionToken,
        'riderName': nameOfUser,
        'pickup': pickUpAddress,
        'destination': dropOffDestinationAddress,
      });

      debugPrint('FCM ride notification queued by Cloud Functions.');
    } on FirebaseFunctionsException catch (error) {
      debugPrint(
        'Cloud Function sendRideNotification failed: ${error.code} ${error.message}',
      );
    } catch (error) {
      debugPrint('Unexpected ride notification error: $error');
    }
  }
}
