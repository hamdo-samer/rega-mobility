import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/models/driver_model.dart';
import 'package:driver_app/services/driver_connection_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('earnings_analytics'))),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance.ref('allDrivers/$uid').onValue,
        builder: (context, snapshot) {
          final rawData = snapshot.data?.snapshot.value;
          final data = rawData is Map ? rawData : {};
          final driver = DriverModel.fromSnapshotValue(rawData, id: uid);
          final total = driver.earnings;
          final weekly = _weeklyValues(data['weeklyEarnings']);
          final manager = context.watch<DriverConnectionManager>();

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: context.tr('net_earnings'),
                      value: '\$${total.toStringAsFixed(2)}',
                      icon: Icons.trending_up_rounded,
                      accent: const Color(0xFF50E078),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: context.tr('online_hours'),
                      value: _hours(manager.onlineDuration),
                      icon: Icons.schedule_rounded,
                      accent: SaberPalette.goldAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: context.tr('total_km'),
                      value: manager.totalKm.toStringAsFixed(1),
                      icon: Icons.route_rounded,
                      accent: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                height: 320,
                padding: const EdgeInsets.fromLTRB(14, 24, 14, 14),
                decoration: BoxDecoration(
                  color: SaberPalette.cardGrey,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: SaberPalette.goldAccent.withValues(alpha: 0.28),
                  ),
                ),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: SaberPalette.whiteText.withValues(alpha: 0.08),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
                            final index = value.toInt();
                            return Text(
                              index >= 0 && index < days.length
                                  ? days[index]
                                  : '',
                              style: const TextStyle(
                                color: SaberPalette.whiteText,
                                fontWeight: FontWeight.w700,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < weekly.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: weekly[i],
                              width: 20,
                              borderRadius: BorderRadius.circular(6),
                              gradient: const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [SaberPalette.goldAccent, Colors.white],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static double _asDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  static List<double> _weeklyValues(dynamic value) {
    if (value is List) {
      return List.generate(
        7,
        (index) => index < value.length ? _asDouble(value[index]) : 0,
      );
    }
    if (value is Map) {
      const keys = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
      return keys.map((key) => _asDouble(value[key])).toList();
    }
    return const [0, 0, 0, 0, 0, 0, 0];
  }

  static String _hours(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '$hours:${minutes.toString().padLeft(2, '0')}';
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 116,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SaberPalette.cardGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: accent, size: 22),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: SaberPalette.whiteText,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SaberPalette.whiteText.withValues(alpha: 0.62),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
