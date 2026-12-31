import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  String walletBalance = "0.0";
  int tripsToday = 0;
  String earningsToday = "0.0";
  List<Map<dynamic, dynamic>> earningsHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchEarningsData();
  }

  void _fetchEarningsData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    String uid = user.uid;

    DatabaseReference driverRef = FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid);

    // 1. Fetch wallet balance
    driverRef.child("wallet_balance").onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        setState(() {
          walletBalance = event.snapshot.value.toString();
        });
      }
    });

    // 2. Fetch Trips Today and Earnings Today (simplified, ideally filter by date server-side or in app)
    driverRef.child("earnings_history").onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        Map<dynamic, dynamic> data =
            event.snapshot.value as Map<dynamic, dynamic>;
        List<Map<dynamic, dynamic>> history = [];
        double textEarningsToday = 0.0;
        int tempTripsToday = 0;

        DateTime now = DateTime.now();

        data.forEach((key, value) {
          history.add({"id": key, ...value});

          // Basic date checking logic for "today"
          if (value["timestamp"] != null) {
            DateTime date = DateTime.fromMillisecondsSinceEpoch(
              int.parse(value["timestamp"].toString()),
            );
            if (date.year == now.year &&
                date.month == now.month &&
                date.day == now.day) {
              tempTripsToday++;
              textEarningsToday +=
                  double.tryParse(value["amount"].toString()) ?? 0.0;
            }
          }
        });

        // Sort history by newest first
        history.sort(
          (a, b) => (b["timestamp"] ?? 0).compareTo(a["timestamp"] ?? 0),
        );

        setState(() {
          earningsHistory = history;
          tripsToday = tempTripsToday;
          earningsToday = textEarningsToday.toStringAsFixed(2);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          locale.earnings,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ), // localized "Earnings"
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Color(0xFFC6A75E)),
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Top Header Area
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF0D1F22),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Text(
                  locale
                      .current_balance, // using localized total earnings/balance
                  style: const TextStyle(color: Colors.white54, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  "\$$walletBalance",
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Summary Row (Trips Today, Earnings Today)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _EarningStatCard(
                    title: locale.trips_today,
                    value: tripsToday.toString(),
                    icon: Icons.directions_car,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _EarningStatCard(
                    title: locale.earnings_today,
                    value: "\$$earningsToday",
                    icon: Icons.attach_money,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // History Section
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                color: Color(0xFF0D1F22),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.recent_transactions,
                    style: const TextStyle(
                      color: Color(0xFFC6A75E),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: earningsHistory.isEmpty
                        ? Center(
                            child: Text(
                              locale.no_transactions_yet,
                              style: const TextStyle(color: Colors.white54),
                            ),
                          )
                        : ListView.builder(
                            itemCount: earningsHistory.length,

                            // داخل ListView.builder في ملف earnings_screen.dart
                            itemBuilder: (context, index) {
                              var item = earningsHistory[index];
                              DateTime
                              date = DateTime.fromMillisecondsSinceEpoch(
                                int.tryParse(item["timestamp"].toString()) ?? 0,
                              );

                              // تحديد النوع (trip تعني خصم عمولة أو ربح صافي / deposit تعني شحن رصيد)
                              bool isDeposit = item["type"] == "deposit";

                              return Card(
                                color: const Color(0xFF0D1F22),
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isDeposit
                                        ? Colors.green.withOpacity(0.2)
                                        : Colors.red.withOpacity(0.2),
                                    child: Icon(
                                      isDeposit
                                          ? Icons.add
                                          : Icons.directions_car,
                                      color: isDeposit
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                  title: Text(
                                    item["description"] ??
                                        (isDeposit
                                            ? "Deposit"
                                            : "Trip Net Profit"),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    date.toString().substring(0, 16),
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: Text(
                                    "${isDeposit ? '+' : ''}${item["amount"]} \$",
                                    style: TextStyle(
                                      color: isDeposit
                                          ? Colors.green
                                          : const Color(0xFFC6A75E),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _EarningStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F22),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFC6A75E), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
