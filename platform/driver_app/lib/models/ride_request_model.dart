import 'package:google_maps_flutter/google_maps_flutter.dart';

class RideRequestModel {
  const RideRequestModel({
    required this.tripId,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.pickUpLatLng,
    required this.dropOffLatLng,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.driverId,
    required this.driverName,
    required this.driverPhone,
    required this.driverLocation,
    required this.carDetails,
    required this.carType,
    required this.fareAmount,
    required this.status,
  });

  final String tripId;
  final String userId;
  final String userName;
  final String userPhone;
  final LatLng? pickUpLatLng;
  final LatLng? dropOffLatLng;
  final String pickUpAddress;
  final String dropOffAddress;
  final String driverId;
  final String driverName;
  final String driverPhone;
  final LatLng? driverLocation;
  final String carDetails;
  final String carType;
  final String fareAmount;
  final String status;

  factory RideRequestModel.fromSnapshotValue(Object? value, {String id = ''}) {
    if (value is! Map) {
      return RideRequestModel.empty(tripId: id);
    }
    return RideRequestModel.fromJson(Map<Object?, Object?>.from(value), id: id);
  }

  factory RideRequestModel.fromJson(
    Map<Object?, Object?> json, {
    String id = '',
  }) {
    return RideRequestModel(
      tripId: _string(json['tripID'], fallback: id),
      userId: _string(json['userID']),
      userName: _string(json['userName']),
      userPhone: _string(json['userPhone']),
      pickUpLatLng: _latLng(json['pickUpLatLng']),
      dropOffLatLng: _latLng(json['dropOffLatLng']),
      pickUpAddress: _string(json['pickUpAddress']),
      dropOffAddress: _string(json['dropOffAddress']),
      driverId: _string(json['driverID']),
      driverName: _string(json['driverName']),
      driverPhone: _string(json['driverPhone']),
      driverLocation: _latLng(json['driverLocation']),
      carDetails: _string(json['carDetails']),
      carType: _string(json['carType']),
      fareAmount: _string(json['fareAmount']),
      status: _string(json['status'], fallback: 'new'),
    );
  }

  factory RideRequestModel.empty({String tripId = ''}) {
    return RideRequestModel(
      tripId: tripId,
      userId: '',
      userName: '',
      userPhone: '',
      pickUpLatLng: null,
      dropOffLatLng: null,
      pickUpAddress: '',
      dropOffAddress: '',
      driverId: '',
      driverName: '',
      driverPhone: '',
      driverLocation: null,
      carDetails: '',
      carType: '',
      fareAmount: '',
      status: 'new',
    );
  }

  static String _string(Object? value, {String fallback = ''}) {
    return value?.toString() ?? fallback;
  }

  static LatLng? _latLng(Object? value) {
    if (value is! Map) {
      return null;
    }
    final map = Map<Object?, Object?>.from(value);
    final lat = _double(map['latitude'] ?? map[0] ?? map['0']);
    final lng = _double(map['longitude'] ?? map[1] ?? map['1']);
    if (lat == null || lng == null) {
      return null;
    }
    return LatLng(lat, lng);
  }

  static double? _double(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '');
  }
}
