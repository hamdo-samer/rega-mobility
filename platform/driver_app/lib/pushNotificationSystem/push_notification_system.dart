import 'dart:async';
import 'dart:io';
import 'package:driver_app/driver_info.dart';
import 'package:driver_app/models/RideRequestDetails.dart';
import 'package:driver_app/models/ride_request_model.dart';
import 'package:driver_app/widgets/push_notification_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/loading_dialog.dart';

class PushNotificationSystem {
  static final Set<String> _openedRideRequestIds = {};
  static bool _tokenRefreshListenerStarted = false;

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future<String?> saveFCMToken() async {
    try {
      debugPrint("REGA DRIVER FCM TOKEN: saveFCMToken called");

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        debugPrint("REGA DRIVER FCM TOKEN: no signed-in user");
        return null;
      }

      debugPrint(
        "REGA DRIVER FCM TOKEN: requesting token for ${currentUser.uid}",
      );

      final String? recognitionTokenForDevice = await messaging
          .getToken()
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              debugPrint("REGA DRIVER FCM TOKEN: getToken timed out");
              return null;
            },
          );

      if (recognitionTokenForDevice == null ||
          recognitionTokenForDevice.isEmpty) {
        debugPrint("REGA DRIVER FCM TOKEN: token is null or empty");
        return recognitionTokenForDevice;
      }

      debugPrint("REGA DRIVER FCM TOKEN: $recognitionTokenForDevice");

      final DatabaseReference tokenRef = FirebaseDatabase.instance
          .ref()
          .child("allDrivers")
          .child(currentUser.uid)
          .child("fcmToken");

      await tokenRef.set(recognitionTokenForDevice);
      debugPrint("REGA DRIVER FCM TOKEN: saved to database");

      await messaging.subscribeToTopic("allDrivers");
      await messaging.subscribeToTopic("allUsers");
      debugPrint("REGA DRIVER FCM TOKEN: subscribed to topics");
      _listenForTokenRefresh();

      return recognitionTokenForDevice;
    } catch (error) {
      debugPrint("REGA DRIVER FCM TOKEN ERROR: $error");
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
          debugPrint("REGA DRIVER FCM TOKEN REFRESHED: $refreshedToken");

          final currentUser = FirebaseAuth.instance.currentUser;
          if (currentUser == null) {
            return;
          }

          await FirebaseDatabase.instance
              .ref()
              .child("allDrivers")
              .child(currentUser.uid)
              .child("fcmToken")
              .set(refreshedToken);
        })
        .onError((error) {
          debugPrint("REGA DRIVER FCM TOKEN REFRESH ERROR: $error");
        });
  }

  Future<void> listenForNewNotification(BuildContext context) async {
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        final String rideID = message.data["rideID"];

        fetchRideRequestData(rideID, context);
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage? message) {
      if (message != null) {
        final String rideID = message.data["rideID"];

        fetchRideRequestData(rideID, context);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
      if (message != null) {
        final String rideID = message.data["rideID"];

        fetchRideRequestData(rideID, context);
      }
    });
  }

  Future<void> requestNotificationPermission() async {
    if (Platform.isIOS) {
      final NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('User denied iOS notification permissions');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.authorized) {
        debugPrint('iOS notification permission granted');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        debugPrint('iOS provisional notification permission granted');
      }
    } else if (Platform.isAndroid) {
      // Android 13+ requires runtime permission
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
    }
  }

  void fetchRideRequestData(rideID, context) {
    final rideRequestId = rideID.toString();
    if (_openedRideRequestIds.contains(rideRequestId)) {
      return;
    }
    _openedRideRequestIds.add(rideRequestId);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    final DatabaseReference rideRequestsRef = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(rideID);
    rideRequestsRef.once().then((snap) async {
      Navigator.pop(context);

      final ride = RideRequestModel.fromSnapshotValue(
        snap.snapshot.value,
        id: rideRequestId,
      );
      if (ride.tripId.isEmpty ||
          ride.pickUpLatLng == null ||
          ride.dropOffLatLng == null) {
        _openedRideRequestIds.remove(rideRequestId);
        return;
      }

      playerAudio.setAudioSource(
        AudioSource.asset("assets/audio/alert_sound.mp3"),
      );
      playerAudio.play();

      final RideRequestDetails rideDetails = RideRequestDetails();

      rideDetails.rideID = ride.tripId;
      rideDetails.userName = ride.userName;
      rideDetails.userPhone = ride.userPhone;
      rideDetails.pickupAddress = ride.pickUpAddress;
      rideDetails.destinationAddress = ride.dropOffAddress;
      rideDetails.pickUpLatLng = ride.pickUpLatLng;
      rideDetails.destinationLatLng = ride.dropOffLatLng;

      showDialog(
        context: context,
        builder: (BuildContext context) =>
            PushNotificationDialog(rideRequestDetails: rideDetails),
      );
    });
  }
}
