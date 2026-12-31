import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:rega_driver_app/screens/trip_details_screen.dart'; // ✅ تأكد من إنشاء الملف

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  List<Map<dynamic, dynamic>> tripsHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchTripsHistory();
  }

  void _fetchTripsHistory() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    String uid = user.uid;

    DatabaseReference driverRef = FirebaseDatabase.instance.ref().child("drivers").child(uid).child("trips");

    driverRef.onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
        List<Map<dynamic, dynamic>> history = [];

        data.forEach((key, value) {
          history.add({"id": key, ...value});
        });

        history.sort((a, b) => (b["timestamp"] ?? 0).compareTo(a["timestamp"] ?? 0));

        setState(() {
          tripsHistory = history;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.trips, style: const TextStyle(color: Color(0xFFC6A75E))),
      ),
      backgroundColor: Colors.black,
      body: tripsHistory.isEmpty
          ? Center(child: Text(locale.no_trips_yet, style: const TextStyle(color: Colors.white54, fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: tripsHistory.length,
              itemBuilder: (context, index) {
                var trip = tripsHistory[index];
                DateTime date = DateTime.fromMillisecondsSinceEpoch(int.tryParse(trip["timestamp"].toString()) ?? 0);
                
                return GestureDetector(
                  onTap: () {
                    // ✅ الانتقال لشاشة التفاصيل عند الضغط
                    Navigator.push(context, MaterialPageRoute(builder: (c) => TripDetailsScreen(tripData: trip)));
                  },
                  child: Card(
                    color: const Color(0xFF0D1F22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: const Color(0xFFC6A75E).withOpacity(0.5)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(date.toString().substring(0, 16), style: const TextStyle(color: Colors.white54)),
                              Text("\$${trip["fareAmount"]}", style: const TextStyle(color: Color(0xFFC6A75E), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(color: Colors.white24),
                          _buildLocationRow(Icons.location_on, Colors.green, trip["pickupAddress"]),
                          const SizedBox(height: 10),
                          _buildLocationRow(Icons.location_on, Colors.red, trip["dropOffAddress"]),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String? address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(address ?? "...", style: const TextStyle(color: Colors.white, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}