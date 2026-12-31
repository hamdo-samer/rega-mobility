import 'bid_model.dart';

enum RideStatus {
  pending,    // Created by rider
  assigned,   // Bid selected, waiting for driver acceptance
  accepted,   // Driver accepted assignment
  arrived,    // Driver at pickup
  ongoing,    // Trip started
  completed,  // Trip finished
  cancelled   // Trip cancelled
}

class RideRequestModel {
  final String id;
  final String riderId;
  final String riderName;
  final String officeId;
  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final RideStatus status;
  final String? driverId;
  final double? finalPrice;
  final Map<String, BidModel>? bids;
  final DateTime createdAt;

  RideRequestModel({
    required this.id,
    required this.riderId,
    required this.riderName,
    required this.officeId,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.status,
    this.driverId,
    this.finalPrice,
    this.bids,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'riderId': riderId,
      'riderName': riderName,
      'officeId': officeId,
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropoffLat': dropoffLat,
      'dropoffLng': dropoffLng,
      'status': status.name,
      'driverId': driverId,
      'finalPrice': finalPrice,
      'bids': bids?.map((key, value) => MapEntry(key, value.toMap())),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RideRequestModel.fromMap(Map<dynamic, dynamic> map) {
    Map<String, BidModel>? bidsMap;
    if (map['bids'] != null) {
      bidsMap = (map['bids'] as Map).map(
        (key, value) => MapEntry(key.toString(), BidModel.fromMap(value)),
      );
    }

    return RideRequestModel(
      id: map['id'],
      riderId: map['riderId'],
      riderName: map['riderName'],
      officeId: map['officeId'],
      pickupAddress: map['pickupAddress'],
      dropoffAddress: map['dropoffAddress'],
      pickupLat: map['pickupLat']?.toDouble() ?? 0.0,
      pickupLng: map['pickupLng']?.toDouble() ?? 0.0,
      dropoffLat: map['dropoffLat']?.toDouble() ?? 0.0,
      dropoffLng: map['dropoffLng']?.toDouble() ?? 0.0,
      status: RideStatus.values.firstWhere((e) => e.name == map['status']),
      driverId: map['driverId'],
      finalPrice: map['finalPrice']?.toDouble(),
      bids: bidsMap,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
