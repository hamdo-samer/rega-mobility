import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../shared/models/ride_request_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/services/auth_provider.dart';
import '../shared/utils/app_colors.dart';
import 'request_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Dispatcher Dashboard')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: _initialPosition,
                  onMapCreated: (controller) => _mapController = controller,
                  markers: _markers,
                ),
                _buildDriversOverlay(user?.officeId),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: _buildRequestsList(user?.officeId),
          ),
        ],
      ),
    );
  }

  Widget _buildDriversOverlay(String? officeId) {
    if (officeId == null) return const SizedBox();
    return StreamBuilder<Map<String, dynamic>>(
      stream: _firebaseService.getOnlineDrivers(officeId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        // Update markers logic here
        return Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black54,
            child: Text('Online Drivers: ${snapshot.data!.length}'),
          ),
        );
      },
    );
  }

  Widget _buildRequestsList(String? officeId) {
    if (officeId == null) return const Center(child: Text('No Office Assigned'));
    return StreamBuilder<List<RideRequestModel>>(
      stream: _firebaseService.getOfficeRequests(officeId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final requests = snapshot.data!;
        
        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            return ListTile(
              title: Text('Rider: ${req.riderName}'),
              subtitle: Text('From: ${req.pickupAddress}'),
              trailing: _buildStatusChip(req.status),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RequestDetailsScreen(requestId: req.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusChip(RideStatus status) {
    return Chip(
      label: Text(status.name.toUpperCase()),
      backgroundColor: status == RideStatus.pending ? AppColors.primary : AppColors.darkGrey,
    );
  }
}
