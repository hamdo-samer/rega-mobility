import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../shared/models/ride_request_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/utils/app_colors.dart';

class RequestStatusScreen extends StatelessWidget {
  final String requestId;
  final FirebaseService _firebaseService = FirebaseService();

  RequestStatusScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Status')),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance.ref('rideRequests/$requestId').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final request = RideRequestModel.fromMap(snapshot.data!.snapshot.value as Map);

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusIndicator(request.status),
                const SizedBox(height: 32),
                if (request.status == RideStatus.pending) ...[
                  const Text(
                    'Waiting for Office to Dispatch...',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                if (request.bids != null && request.status == RideStatus.pending) ...[
                  const SizedBox(height: 32),
                  const Text('Incoming Bids', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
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
                            trailing: Text(
                              '\$${bid.price.toStringAsFixed(2)}',
                              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                            onTap: () => _firebaseService.selectBid(requestId, bid.driverId, bid.price),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                if (request.status != RideStatus.pending) ...[
                   _buildTripDetails(request),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusIndicator(RideStatus status) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Text(
        'STATUS: ${status.name.toUpperCase()}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTripDetails(RideRequestModel request) {
    return Column(
      children: [
        const Icon(Icons.directions_car, size: 64, color: AppColors.primary),
        const SizedBox(height: 16),
        Text('Driver Assigned: ${request.driverId ?? "Searching..."}'),
        Text('Price: \$${request.finalPrice?.toStringAsFixed(2) ?? "0.00"}'),
      ],
    );
  }
}
