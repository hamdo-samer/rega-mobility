import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shared/models/ride_request_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/services/auth_provider.dart';
import '../shared/utils/app_colors.dart';
import 'bid_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isOnline = false;

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          Switch(
            value: _isOnline,
            onChanged: (val) => setState(() => _isOnline = val),
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
      body: user?.officeId == null
          ? const Center(child: Text('Wait for Admin to assign you an Office'))
          : StreamBuilder<List<RideRequestModel>>(
              stream: _firebaseService.getOfficeRequests(user!.officeId!),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final requests = snapshot.data!;

                if (!_isOnline) {
                  return const Center(child: Text('Go Online to see requests'));
                }

                if (requests.isEmpty) {
                  return const Center(
                    child: Text('No active requests for your office'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return Card(
                      color: AppColors.darkGrey,
                      child: ListTile(
                        title: Text('Pickup: ${req.pickupAddress}'),
                        subtitle: Text('Dropoff: ${req.dropoffAddress}'),
                        trailing: req.status == RideStatus.pending
                            ? ElevatedButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BidScreen(requestId: req.id),
                                  ),
                                ),
                                child: const Text('BID'),
                              )
                            : Text(req.status.name.toUpperCase()),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
