import 'dart:async';

import 'package:driver_app/driver_info.dart';
import 'package:driver_app/models/RideRequestDetails.dart';
import 'package:driver_app/screens/trip_started_screen.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/widgets/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_geofire/flutter_geofire.dart';

import '../brand_colors.dart';
import 'loading_dialog.dart';

class PushNotificationDialog extends StatefulWidget {
  final RideRequestDetails? rideRequestDetails;

  const PushNotificationDialog({super.key, this.rideRequestDetails});

  @override
  State<PushNotificationDialog> createState() => _PushNotificationDialogState();
}

class _PushNotificationDialogState extends State<PushNotificationDialog> {
  String rideRequestStatus = "";
  Timer? _countdownTimer;
  int _secondsRemaining = 25;

  Future<void> countDownForPushNotification() async {
    const perSecond = Duration(seconds: 1);
    _secondsRemaining = rideRequestTimeout;

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(perSecond, (timer) async {
      rideRequestTimeout = rideRequestTimeout - 1;
      if (mounted) {
        setState(() => _secondsRemaining = rideRequestTimeout);
      }

      if (rideRequestStatus == "accepted") {
        timer.cancel();
        rideRequestTimeout = 25;
        if (mounted) {
          setState(() => _secondsRemaining = rideRequestTimeout);
        }
      }

      if (rideRequestTimeout == 0) {
        await _setRideOfferStatus("timeout");
        if (mounted) {
          Navigator.pop(context);
        }
        timer.cancel();
        rideRequestTimeout = 25;
        if (mounted) {
          setState(() => _secondsRemaining = rideRequestTimeout);
        }
        playerAudio.stop();
      }
    });
  }

  Future<void> _setRideOfferStatus(String status) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final rideId = widget.rideRequestDetails?.rideID;
    if (uid == null || rideId == null) {
      return;
    }

    final ref = FirebaseDatabase.instance
        .ref()
        .child("allDrivers")
        .child(uid)
        .child("newRideStatus");
    final snapshot = await ref.get();
    if (snapshot.value?.toString() == rideId) {
      await ref.set(status);
    }
  }

  Future<void> fetchRideStatus(BuildContext context) async {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    final DatabaseReference rideStatusRef = FirebaseDatabase.instance
        .ref()
        .child("allDrivers")
        .child(FirebaseAuth.instance.currentUser!.uid)
        .child("newRideStatus");

    try {
      final snapData = await rideStatusRef.once();
      String myRideStatusValue = "";

      if (snapData.snapshot.value != null) {
        myRideStatusValue = snapData.snapshot.value.toString();
      }

      if (myRideStatusValue != widget.rideRequestDetails!.rideID) {
        if (context.mounted) {
          Navigator.pop(context);
          Navigator.pop(context);
          if (myRideStatusValue == "cancelled") {
            displaySnackBar(context.tr('ride_cancelled'), context);
          } else if (myRideStatusValue == "timeout") {
            displaySnackBar(context.tr('ride_timeout'), context);
          } else {
            displaySnackBar(context.tr('ride_deleted'), context);
          }
        }
        return;
      }

      final callable = FirebaseFunctions.instanceFor(
        region: 'europe-west1',
      ).httpsCallable('acceptRideTransaction');
      await callable.call({'rideId': widget.rideRequestDetails!.rideID});

      driverPositionInitialStreamSubscription?.pause();
      await Geofire.removeLocation(FirebaseAuth.instance.currentUser!.uid);

      if (!context.mounted) {
        return;
      }
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) =>
              TripStartedScreen(tripInfo: widget.rideRequestDetails),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Accept ride failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!context.mounted) {
        return;
      }
      Navigator.pop(context);
      Navigator.pop(context);
      displaySnackBar(context.tr('api_error'), context);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    countDownForPushNotification();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: Container(
        margin: const EdgeInsets.all(5),
        width: double.infinity,
        decoration: BoxDecoration(
          color: SaberPalette.cardGrey,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: SaberPalette.goldAccent.withValues(alpha: 0.28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 27.0),

            Image.asset("assets/images/userapplogo.png", width: 220),

            const SizedBox(height: 16.0),

            Text(
              context.tr('ride_request').toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 12.0),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: SaberPalette.goldAccent.withValues(alpha: 0.38),
                ),
              ),
              child: Text(
                '${_secondsRemaining}s',
                style: const TextStyle(
                  color: SaberPalette.goldAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),

            const SizedBox(height: 12.0),

            Divider(
              height: 1,
              color: SaberPalette.goldAccent.withValues(alpha: 0.38),
              thickness: 1,
            ),

            const SizedBox(height: 10.0),

            Padding(
              padding: const EdgeInsets.all(17.0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _RequestIconBadge(
                        icon: Icons.person_pin_circle_rounded,
                        backgroundColor: SaberPalette.goldAccent,
                        iconColor: Colors.black,
                      ),

                      const SizedBox(width: 18),

                      Expanded(
                        child: Text(
                          widget.rideRequestDetails!.pickupAddress.toString(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 17),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _RequestIconBadge(
                        icon: Icons.flag_rounded,
                        backgroundColor: SaberPalette.blackBackground,
                        borderColor: SaberPalette.goldAccent,
                      ),

                      const SizedBox(width: 18),

                      Expanded(
                        child: Text(
                          widget.rideRequestDetails!.destinationAddress
                              .toString(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Divider(
              height: 1,
              color: SaberPalette.goldAccent.withValues(alpha: 0.38),
              thickness: 1,
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        playerAudio.stop();
                        await _setRideOfferStatus("cancelled");
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SaberPalette.cardGrey,
                        foregroundColor: SaberPalette.whiteText,
                        side: BorderSide(
                          color: SaberPalette.goldAccent.withValues(
                            alpha: 0.38,
                          ),
                        ),
                      ),
                      child: Text(
                        context.tr('cancel').toUpperCase(),
                        style: const TextStyle(color: SaberPalette.whiteText),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        playerAudio.stop();

                        setState(() {
                          rideRequestStatus = "accepted";
                        });

                        fetchRideStatus(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SaberPalette.goldAccent,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        context.tr('accept').toUpperCase(),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestIconBadge extends StatelessWidget {
  const _RequestIconBadge({
    required this.icon,
    required this.backgroundColor,
    this.iconColor = SaberPalette.goldAccent,
    this.borderColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(
          color: borderColor ?? SaberPalette.goldAccent.withValues(alpha: 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: SaberPalette.goldAccent.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: 23),
    );
  }
}
