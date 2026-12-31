import 'package:flutter/material.dart';
import 'package:rega_driver_app/pushNotifications/push_notification_system.dart';
import 'package:rega_driver_app/screens/home_screen.dart';
import 'package:rega_driver_app/screens/earnings_screen.dart';
import 'package:rega_driver_app/screens/trips_screen.dart';
import 'package:rega_driver_app/screens/profile_screen.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/screens/active_trip_screen.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  TabController? controller;
  int indexSelected = 0;

  @override
  void initState() {
    super.initState();
    PushNotificationSystem notificationSystem = PushNotificationSystem();
    notificationSystem.generateAndSaveToken(); // لتحديث التوكن في القاعدة
    notificationSystem.listenForNewNotifications(context);
    controller = TabController(length: 4, vsync: this);
    _restoreActiveTrip();
  }

  void _restoreActiveTrip() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    String uid = currentUser.uid;
    var snap = await FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid)
        .child("activeTripId")
        .once();
    if (snap.snapshot.value != null && mounted) {
      String tripId = snap.snapshot.value.toString();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) => ActiveTripScreen(rideRequestId: tripId),
        ),
      );
    }
  }

  @override
  void dispose() {
    controller!.dispose();
    super.dispose();
  }

  onBarItemClicked(int i) {
    setState(() {
      indexSelected = i;
      controller!.index = indexSelected;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      // ط§ظ„طھط؛ظٹظٹط± ظ‡ظ†ط§: ظ†ط³طھط®ط¯ظ… IndexedStack ظ„ط¶ظ…ط§ظ† ط¹ط¯ظ… ط§ط®طھظپط§ط، ط§ظ„ط­ط§ظ„ط© ظˆط³ظ‡ظˆظ„ط© ط§ظ„ط¹ط±ط¶
      body: TabBarView(
        physics: const NeverScrollableScrollPhysics(),
        controller: controller,
        children: const [
          HomeScreen(),
          EarningsScreen(),
          TripsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: locale.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.credit_card),
            label: locale.total_earnings,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: locale.trips,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: locale.profile,
          ),
        ],
        currentIndex: indexSelected,
        // تأكد من هذه الألوان لكي تظهر الأزرار بوضوح
        backgroundColor: const Color(0xFF0D1F22),
        unselectedItemColor: Colors.white54,
        selectedItemColor: const Color(0xFFC6A75E),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: onBarItemClicked,
      ),
    );
  }
}
