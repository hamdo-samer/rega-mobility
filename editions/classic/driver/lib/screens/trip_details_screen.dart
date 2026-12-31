import 'package:flutter/material.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';

class TripDetailsScreen extends StatelessWidget {
  final Map tripData;
  const TripDetailsScreen({super.key, required this.tripData});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(locale.active_trip, style: const TextStyle(color: Color(0xFFC6A75E))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.history_edu, color: Color(0xFFC6A75E), size: 80),
            const SizedBox(height: 20),
            _buildDetailCard(locale),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(AppLocalizations locale) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildInfoRow(locale.pickup_address, tripData["pickupAddress"], Icons.circle, Colors.green),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white12)),
          _buildInfoRow(locale.dropoff_address, tripData["dropOffAddress"], Icons.location_on, Colors.red),
          const Divider(color: Color(0xFFC6A75E), height: 40),
          _buildPriceRow(locale.trip_fare, tripData["fareAmount"]),
          _buildPriceRow(locale.app_commission, tripData["commission"], isNegative: true),
          const Divider(color: Colors.white12),
          _buildPriceRow(locale.driver_net, tripData["net"], isTotal: true),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String? val, IconData icon, Color iconColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 5),
        Row(
          children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: 10),
            Expanded(child: Text(val ?? "...", style: const TextStyle(color: Colors.white, fontSize: 15))),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, dynamic val, {bool isNegative = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isTotal ? Colors.white : Colors.white70, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text("${isNegative ? '-' : ''}\$$val", style: TextStyle(color: isNegative ? Colors.red : (isTotal ? const Color(0xFFC6A75E) : Colors.white), fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}