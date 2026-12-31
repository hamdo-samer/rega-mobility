import 'package:google_maps_flutter/google_maps_flutter.dart';

class RideRequestDetails {
  String? rideRequestId;
  String? userName;
  String? userPhone;
  String? pickupAddress;
  String? dropOffAddress;
  LatLng? pickupLocation;
  LatLng? dropOffLocation;

  RideRequestDetails({
    this.rideRequestId,
    this.userName,
    this.userPhone,
    this.pickupAddress,
    this.dropOffAddress,
    this.pickupLocation,
    this.dropOffLocation,
  });
}