import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'bids_design_widget.dart';
import '../l10n/app_localizations.dart';

class DriverBidsList extends StatelessWidget {
  final DatabaseReference rideRequestRef;
  final Function(Map) onAcceptBid;

  const DriverBidsList({
    super.key,
    required this.rideRequestRef,
    required this.onAcceptBid,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // سحب النص من ملفات اللغة
          Text(
            locale.driverBids, // أو أضف مفتاح driverOffers في ملفات الـ ARB
            style: const TextStyle(
              color: Color(0xFFC6A75E),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          StreamBuilder(
            stream: rideRequestRef.child("bids").onValue,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                Map bidsData = snapshot.data!.snapshot.value as Map;
                List<Map> bidsList = [];
                bidsData.forEach((key, value) {
                  var bid = Map<String, dynamic>.from(value);
                  bid['bidId'] = key;
                  bidsList.add(bid);
                });

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: bidsList.length,
                  itemBuilder: (context, index) {
                    return BidDesignWidget(
                      driverName: bidsList[index]["driverName"] ?? "Driver",
                      rate: bidsList[index]["driverRating"] ?? "5.0",
                      price: bidsList[index]["bidAmount"].toString(),
                      onAccept: () => onAcceptBid(bidsList[index]),
                    );
                  },
                );
              } else {
                return const Padding(
                  padding: EdgeInsets.all(30.0),
                  child: CircularProgressIndicator(color: Color(0xFFC6A75E)),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
