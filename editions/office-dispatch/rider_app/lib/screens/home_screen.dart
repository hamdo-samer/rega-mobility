import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../shared/models/office_model.dart';
import '../shared/models/ride_request_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/services/auth_provider.dart';
import '../shared/utils/app_colors.dart';
import 'request_status_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  GoogleMapController? _mapController;
  OfficeModel? _selectedOffice;
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialPosition,
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
          ),
          
          // Office Selection & Request Form
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StreamBuilder<List<OfficeModel>>(
                    stream: _firebaseService.getOffices(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const LinearProgressIndicator();
                      final offices = snapshot.data!;
                      return DropdownButtonFormField<OfficeModel>(
                        initialValue: _selectedOffice,
                        decoration: const InputDecoration(labelText: 'Select Office'),
                        items: offices.map((o) => DropdownMenuItem(
                          value: o,
                          child: Text(o.name),
                        )).toList(),
                        onChanged: (val) => setState(() => _selectedOffice = val),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pickupController,
                    decoration: const InputDecoration(
                      labelText: 'Pickup Location',
                      prefixIcon: Icon(Icons.location_on, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _dropoffController,
                    decoration: const InputDecoration(
                      labelText: 'Dropoff Location',
                      prefixIcon: Icon(Icons.flag, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: (_selectedOffice == null || user == null) 
                        ? null 
                        : () => _requestRide(user),
                    child: const Text('REQUEST RIDE'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestRide(user) async {
    final request = RideRequestModel(
      id: '', // Will be set by Firebase
      riderId: user.uid,
      riderName: user.name,
      officeId: _selectedOffice!.id,
      pickupAddress: _pickupController.text,
      dropoffAddress: _dropoffController.text,
      pickupLat: 0.0, // Should be from geocoding
      pickupLng: 0.0,
      dropoffLat: 0.0,
      dropoffLng: 0.0,
      status: RideStatus.pending,
      createdAt: DateTime.now(),
    );

    final requestId = await _firebaseService.createRideRequest(request);
    
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RequestStatusScreen(requestId: requestId),
        ),
      );
    }
  }
}
