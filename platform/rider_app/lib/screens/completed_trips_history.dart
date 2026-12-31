import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/services/invoice_pdf_service.dart';
import '../brand_colors.dart';

class CompletedTripsHistory extends StatefulWidget {
  const CompletedTripsHistory({super.key});

  @override
  State<CompletedTripsHistory> createState() => _CompletedTripsHistoryState();
}

class _CompletedTripsHistoryState extends State<CompletedTripsHistory> {
  Query get completedTripsQuery => FirebaseDatabase.instance
      .ref()
      .child("rideRequests")
      .orderByChild("userID")
      .equalTo(FirebaseAuth.instance.currentUser!.uid);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('completed_trips'),
          style: const TextStyle(color: SaberPalette.goldAccent),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: SaberPalette.goldAccent),
        ),
      ),
      body: StreamBuilder(
        stream: completedTripsQuery.onValue,
        builder: (BuildContext context, dataSnapshot) {
          if (dataSnapshot.hasError) {
            return Center(
              child: Text(
                context.tr('error_occurred'),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!(dataSnapshot.hasData) ||
              dataSnapshot.data!.snapshot.value == null) {
            return Center(
              child: Text(
                context.tr('no_record_found'),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final Map tripsMap = dataSnapshot.data!.snapshot.value as Map;
          final List allTripsList = [];
          tripsMap.forEach(
            (key, value) => allTripsList.add({"key": key, ...value}),
          );

          final completedTripsList = allTripsList
              .where((trip) => trip["status"] == "ended")
              .toList();

          if (completedTripsList.isEmpty) {
            return Center(
              child: _EmptyTripsState(
                message: context.tr('empty_trips_message'),
              ),
            );
          }

          return ListView.builder(
            shrinkWrap: true,
            itemCount: completedTripsList.length,
            itemBuilder: ((context, index) {
              final trip = completedTripsList[index];

              return _TripHistoryCard(
                trip: trip,
                pickup: trip["pickUpAddress"].toString(),
                dropoff: trip["dropOffAddress"].toString(),
                fare: "\$ ${trip["fareAmount"]}",
              );
            }),
          );
        },
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  const _TripHistoryCard({
    required this.trip,
    required this.pickup,
    required this.dropoff,
    required this.fare,
  });

  final Map trip;
  final String pickup;
  final String dropoff;
  final String fare;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 82,
            child: CustomPaint(painter: _RouteTimelinePainter()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pickup,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SaberPalette.whiteText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  dropoff,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SaberPalette.whiteText.withValues(alpha: 0.72),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 104,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fare,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: SaberPalette.goldAccent,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                IconButton(
                  tooltip: context.tr('download_invoice'),
                  onPressed: () {
                    final fareAmount =
                        double.tryParse(
                          trip['fareAmount']?.toString() ?? '0',
                        ) ??
                        0;
                    final commissionAmount =
                        double.tryParse(
                          trip['platformCommissionAmount']?.toString() ?? '',
                        ) ??
                        fareAmount * 0.25;
                    InvoicePdfService.downloadTripInvoice(
                      rideId: trip['key']?.toString() ?? '',
                      pickup: pickup,
                      dropoff: dropoff,
                      riderName: trip['userName']?.toString() ?? '',
                      driverName: trip['driverName']?.toString() ?? '',
                      fareAmount: fareAmount,
                      commissionAmount: commissionAmount,
                      commissionStatus:
                          trip['platformCommissionStatus']?.toString() ?? 'due',
                    );
                  },
                  icon: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: SaberPalette.goldAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTripsState extends StatelessWidget {
  const _EmptyTripsState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              SaberPalette.goldAccent.withValues(alpha: 0.14),
              SaberPalette.cardGrey,
            ],
          ),
          border: Border.all(
            color: SaberPalette.goldAccent.withValues(alpha: 0.24),
          ),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: SaberPalette.whiteText,
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RouteTimelinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = SaberPalette.whiteText.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dashHeight = 5.0;
    const dashSpace = 5.0;
    var startY = 18.0;
    while (startY < size.height - 18) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        linePaint,
      );
      startY += dashHeight + dashSpace;
    }

    canvas.drawCircle(
      Offset(size.width / 2, 12),
      7,
      Paint()..color = SaberPalette.goldAccent,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height - 12),
      7,
      Paint()..color = SaberPalette.whiteText,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
