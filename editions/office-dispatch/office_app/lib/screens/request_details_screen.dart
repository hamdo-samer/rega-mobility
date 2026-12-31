import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../shared/models/ride_request_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/utils/app_colors.dart';

class RequestDetailsScreen extends StatelessWidget {
  final String requestId;
  final FirebaseService _firebaseService = FirebaseService();

  RequestDetailsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Details')),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance.ref('rideRequests/$requestId').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final request = RideRequestModel.fromMap(snapshot.data!.snapshot.value as Map);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoSection('Rider', request.riderName),
                _buildInfoSection('Pickup', request.pickupAddress),
                _buildInfoSection('Dropoff', request.dropoffAddress),
                const Divider(height: 32),
                const Text('Bids from Drivers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (request.bids == null || request.bids!.isEmpty)
                  const Center(child: Text('No bids yet'))
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: request.bids!.length,
                      itemBuilder: (context, index) {
                        final bid = request.bids!.values.elementAt(index);
                        return Card(
                          color: AppColors.darkGrey,
                          child: ListTile(
                            title: Text(bid.driverName),
                            subtitle: Text('ETA: ${bid.eta}'),
                            trailing: Text('\$${bid.price.toStringAsFixed(2)}'),
                            onLongPress: () => _firebaseService.selectBid(requestId, bid.driverId, bid.price),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                if (request.status == RideStatus.pending && request.bids != null)
                   ElevatedButton(
                     onPressed: () {
                       // Logic to auto-select best bid
                     },
                     child: const Text('AUTO-SELECT BEST BID'),
                   ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoSection(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
