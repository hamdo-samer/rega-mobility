import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:rega_driver_app/models/ride_request_details.dart';
import 'package:rega_driver_app/screens/active_trip_screen.dart';

class NotificationDialog extends StatefulWidget {
  // نستقبل الكائن الكامل الذي يحتوي بداخله على الـ ID وكل التفاصيل
  final RideRequestDetails? rideRequestDetails;

  const NotificationDialog({super.key, this.rideRequestDetails});

  @override
  State<NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<NotificationDialog> {
  int timerSeconds = 30;
  TextEditingController priceController = TextEditingController();
  bool bidSent = false;
  StreamSubscription<DatabaseEvent>? requestListener;
  final AudioPlayer audioPlayer = AudioPlayer();

  void startTimer() {
    audioPlayer.play(AssetSource("sounds/alert.mp3"));
    audioPlayer.setReleaseMode(ReleaseMode.loop);

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerSeconds <= 0) {
        timer.cancel();
        if (mounted) Navigator.pop(context);
      } else {
        if (mounted) {
          setState(() {
            timerSeconds--;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    audioPlayer.stop();
    audioPlayer.dispose();
    requestListener?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1F22),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC6A75E), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            // العداد التنازلي
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    value: timerSeconds / 30,
                    color: const Color(0xFFC6A75E),
                    backgroundColor: Colors.white24,
                  ),
                ),
                Text("$timerSeconds", style: const TextStyle(color: Colors.white)),
              ],
            ),
            const SizedBox(height: 15),
            Image.asset("assets/images/user_marker.png", width: 80), 
            const SizedBox(height: 10),
            Text(
              bidSent ? locale.waiting_user : locale.new_trip_request,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFFC6A75E)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Divider(color: Colors.white24, thickness: 1),
            ),

            // عرض البيانات الحقيقية
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _locationRow(Icons.location_on, Colors.green, widget.rideRequestDetails?.pickupAddress ?? "..."),
                  const SizedBox(height: 20),
                  _locationRow(Icons.location_on, Colors.red, widget.rideRequestDetails?.dropOffAddress ?? "..."),
                  const SizedBox(height: 20),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter your offer (Fare)",
                      hintStyle: const TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFFC6A75E)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.attach_money, color: Color(0xFFC6A75E)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            _actionButtons(locale),
          ],
        ),
      ),
    );
  }

  Widget _locationRow(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 25),
        const SizedBox(width: 10),
        Expanded(child: Text(address, style: const TextStyle(color: Colors.white, fontSize: 15))),
      ],
    );
  }

  Widget _actionButtons(AppLocalizations locale) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context),
              child: Text(locale.decline, style: const TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: bidSent ? null : () async {
                if (priceController.text.trim().isEmpty) return;
                
                setState(() { bidSent = true; });

                String uid = FirebaseAuth.instance.currentUser!.uid;
                DatabaseReference driverRef = FirebaseDatabase.instance.ref().child("drivers").child(uid);
                var snap = await driverRef.once();
                if (snap.snapshot.value != null) {
                  Map driverData = snap.snapshot.value as Map;
                  String driverName = driverData["name"] ?? "Driver";
                  
                  // Submit Bid
                  DatabaseReference bidRef = FirebaseDatabase.instance
                      .ref()
                      .child("rideRequests")
                      .child(widget.rideRequestDetails!.rideRequestId!)
                      .child("bids")
                      .child(uid);
                      
                  await bidRef.set({
                    "driverId": uid,
                    "driverName": driverName,
                    "price": priceController.text.trim(),
                    "driver_details": driverData
                  });
                  
                  // Listen for User Acceptance
                  requestListener = FirebaseDatabase.instance.ref().child("rideRequests").child(widget.rideRequestDetails!.rideRequestId!).onValue.listen((event) {
                    if (event.snapshot.value != null) {
                       Map data = event.snapshot.value as Map;
                       if (data["status"] == "accepted" && data["driverId"] == uid) {
                          if (mounted) {
                             FirebaseDatabase.instance.ref().child("drivers").child(uid).update({"activeTripId": widget.rideRequestDetails!.rideRequestId!});
                             Navigator.pop(context);
                             Navigator.push(context, MaterialPageRoute(builder: (c) => ActiveTripScreen(rideRequestId: widget.rideRequestDetails!.rideRequestId!)));
                          }
                       } else if (data["status"] == "accepted" && data["driverId"] != uid) {
                          // someone else accepted
                          if (mounted) Navigator.pop(context);
                       }
                    }
                  });
                }
              },
              child: bidSent ? const CircularProgressIndicator(color: Colors.white) : Text(locale.send_offer, style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}