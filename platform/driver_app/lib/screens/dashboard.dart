import 'package:driver_app/screens/tab/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('allDrivers/$uid').onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final driverData = snapshot.data?.snapshot.value;
        final driverMap = driverData is Map ? driverData : {};
        final status = driverMap['status']?.toString() ?? 'pending';

        if (status != 'approved') {
          return DriverPendingApprovalScreen(
            driverId: uid,
            status: status,
            reviewNotes: driverMap['reviewNotes']?.toString() ?? '',
          );
        }

        return HomeScreen(driverData: Map<dynamic, dynamic>.from(driverMap));
      },
    );
  }
}
