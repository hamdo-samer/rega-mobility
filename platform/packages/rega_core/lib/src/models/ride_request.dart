import 'package:meta/meta.dart';
import '../enums.dart';

@immutable
class RideRequest {
  const RideRequest({
    required this.id,
    required this.userId,
    required this.pickupAddress,
    required this.dropOffAddress,
    required this.status,
    this.driverId,
    this.fareAmount = 0,
  });

  final String id;
  final String userId;
  final String? driverId;
  final String pickupAddress;
  final String dropOffAddress;
  final RideStatus status;
  final double fareAmount;

  factory RideRequest.fromMap(String id, Map<dynamic, dynamic> map) {
    return RideRequest(
      id: id,
      userId: map['userID']?.toString() ?? '',
      driverId: map['driverID']?.toString(),
      pickupAddress: map['pickUpAddress']?.toString() ?? '',
      dropOffAddress: map['dropOffAddress']?.toString() ?? '',
      status: RideStatus.fromValue(map['status']?.toString() ?? ''),
      fareAmount: _toDouble(map['fareAmount']),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'tripID': id,
      'userID': userId,
      'driverID': driverId,
      'pickUpAddress': pickupAddress,
      'dropOffAddress': dropOffAddress,
      'status': status.value,
      'fareAmount': fareAmount,
    };
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
