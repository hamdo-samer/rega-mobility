import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/screens/completed_trips_history.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('trip_history'))),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref('rideRequests')
            .orderByChild('driverID')
            .equalTo(uid)
            .onValue,
        builder: (context, snapshot) {
          final value = snapshot.data?.snapshot.value;
          final total = value is Map
              ? value.values.where((trip) {
                  return trip is Map && trip['status'] == 'ended';
                }).length
              : 0;

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: SaberPalette.cardGrey,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: SaberPalette.goldAccent.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: [
                    CustomPaint(
                      size: const Size(76, 76),
                      painter: _TripSignalPainter(),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('completed_trips_metric'),
                            style: const TextStyle(
                              color: SaberPalette.whiteText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            total.toString(),
                            style: const TextStyle(
                              color: SaberPalette.goldAccent,
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CompletedTripsHistory(),
                    ),
                  );
                },
                icon: const Icon(Icons.history_rounded),
                label: Text(context.tr('view_detailed_trip_cards')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SaberPalette.goldAccent,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(54),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TripSignalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = SaberPalette.goldAccent;

    canvas.drawCircle(center, 30, paint);
    canvas.drawCircle(
      center,
      18,
      paint..color = Colors.white.withValues(alpha: 0.75),
    );
    canvas.drawCircle(center, 6, Paint()..color = SaberPalette.goldAccent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
