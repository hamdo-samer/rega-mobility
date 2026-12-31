import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/services/invoice_pdf_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class CompletedTripsHistory extends StatefulWidget {
  const CompletedTripsHistory({super.key});

  @override
  State<CompletedTripsHistory> createState() => _CompletedTripsHistoryState();
}

class _CompletedTripsHistoryState extends State<CompletedTripsHistory>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  Query get completedTripsQuery => FirebaseDatabase.instance
      .ref()
      .child('rideRequests')
      .orderByChild('driverID')
      .equalTo(FirebaseAuth.instance.currentUser!.uid);

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('completed_trips'))),
      body: StreamBuilder<DatabaseEvent>(
        stream: completedTripsQuery.onValue,
        builder: (context, dataSnapshot) {
          if (dataSnapshot.hasError) {
            return Center(
              child: Text(
                context.tr('unable_load_trips'),
                style: const TextStyle(color: SaberPalette.whiteText),
              ),
            );
          }

          final value = dataSnapshot.data?.snapshot.value;
          if (value is! Map) {
            return _EmptyTrips(controller: _shimmerController);
          }

          final completedTripsList = <Map<dynamic, dynamic>>[];
          value.forEach((key, trip) {
            if (trip is Map && trip['status'] == 'ended') {
              completedTripsList.add({'key': key, ...trip});
            }
          });

          if (completedTripsList.isEmpty) {
            return _EmptyTrips(controller: _shimmerController);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: completedTripsList.length,
            itemBuilder: (context, index) {
              return _TripCard(trip: completedTripsList[index]);
            },
          );
        },
      ),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ShimmerEmptyPainter(progress: controller.value),
            child: SizedBox(
              width: 290,
              height: 190,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Text(
                    context.tr('empty_trips_message'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SaberPalette.whiteText,
                      fontSize: 18,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Map<dynamic, dynamic> trip;

  @override
  Widget build(BuildContext context) {
    final fare = double.tryParse(trip['fareAmount']?.toString() ?? '0') ?? 0;
    final commission =
        double.tryParse(trip['platformCommissionAmount']?.toString() ?? '0') ??
        (fare * 0.25);
    final commissionStatus =
        trip['platformCommissionStatus']?.toString() ?? 'due';
    final payment = trip['paymentMethod']?.toString() ?? 'cash';
    final pickup = trip['pickUpAddress']?.toString() ?? context.tr('pickup');
    final dropoff =
        trip['dropOffAddress']?.toString() ?? context.tr('destination');
    final time =
        trip['completedAt']?.toString() ?? trip['time']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SaberPalette.goldAccent.withValues(alpha: 0.18),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CustomPaint(size: const Size(24, 82), painter: _RouteDotsPainter()),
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
                const SizedBox(height: 20),
                Text(
                  dropoff,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SaberPalette.whiteText.withValues(alpha: 0.76),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${fare.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: SaberPalette.goldAccent,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  payment.toUpperCase(),
                  style: const TextStyle(
                    color: SaberPalette.whiteText,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: SaberPalette.whiteText.withValues(alpha: 0.52),
                    fontSize: 10,
                  ),
                ),
                IconButton(
                  tooltip: context.tr('download_invoice'),
                  onPressed: () => InvoicePdfService.downloadTripInvoice(
                    rideId: trip['key']?.toString() ?? '',
                    pickup: pickup,
                    dropoff: dropoff,
                    riderName: trip['userName']?.toString() ?? '',
                    driverName: trip['driverName']?.toString() ?? '',
                    fareAmount: fare,
                    commissionAmount: commission,
                    commissionStatus: commissionStatus,
                  ),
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

class _RouteDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 2;
    for (double y = 18; y < size.height - 18; y += 8) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, y + 4),
        linePaint,
      );
    }
    canvas.drawCircle(
      Offset(size.width / 2, 10),
      6,
      Paint()..color = SaberPalette.goldAccent,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height - 10),
      6,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShimmerEmptyPainter extends CustomPainter {
  const _ShimmerEmptyPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(22));
    canvas.drawRRect(rrect, Paint()..color = SaberPalette.cardGrey);
    final shimmer = LinearGradient(
      begin: Alignment(-1 + progress * 2, -1),
      end: Alignment(progress * 2, 1),
      colors: [
        SaberPalette.goldAccent.withValues(alpha: 0.05),
        SaberPalette.goldAccent.withValues(alpha: 0.28),
        SaberPalette.goldAccent.withValues(alpha: 0.05),
      ],
    ).createShader(rect);
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = shimmer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _ShimmerEmptyPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
