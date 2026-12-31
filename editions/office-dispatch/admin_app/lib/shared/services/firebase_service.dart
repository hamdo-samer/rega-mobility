import 'package:firebase_database/firebase_database.dart';
import '../models/ride_request_model.dart';
import '../models/user_model.dart';
import '../models/office_model.dart';
import '../models/bid_model.dart';

class FirebaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // User operations
  Future<void> saveUser(UserModel user) async {
    await _db.ref('users/${user.uid}').set(user.toMap());
    if (user.role == UserRole.driver && user.officeId != null) {
      await _db.ref('offices/${user.officeId}/drivers/${user.uid}').set(true);
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.ref('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;
      return UserModel.fromMap(event.snapshot.value as Map);
    });
  }

  // Office operations
  Stream<List<OfficeModel>> getOffices() {
    return _db.ref('offices').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final map = event.snapshot.value as Map;
      return map.entries.map((e) => OfficeModel.fromMap(e.value)).toList();
    });
  }

  // Ride Request operations
  Future<String> createRideRequest(RideRequestModel request) async {
    final ref = _db.ref('rideRequests').push();
    final newRequest = RideRequestModel(
      id: ref.key!,
      riderId: request.riderId,
      riderName: request.riderName,
      officeId: request.officeId,
      pickupAddress: request.pickupAddress,
      dropoffAddress: request.dropoffAddress,
      pickupLat: request.pickupLat,
      pickupLng: request.pickupLng,
      dropoffLat: request.dropoffLat,
      dropoffLng: request.dropoffLng,
      status: request.status,
      createdAt: request.createdAt,
    );
    await ref.set(newRequest.toMap());
    return ref.key!;
  }

  Stream<List<RideRequestModel>> getOfficeRequests(String officeId) {
    return _db
        .ref('rideRequests')
        .orderByChild('officeId')
        .equalTo(officeId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];
      final map = event.snapshot.value as Map;
      return map.entries
          .map((e) => RideRequestModel.fromMap(e.value))
          .where((r) => r.status != RideStatus.completed && r.status != RideStatus.cancelled)
          .toList();
    });
  }

  // Bidding operations
  Future<void> placeBid(String requestId, BidModel bid) async {
    await _db.ref('rideRequests/$requestId/bids/${bid.driverId}').set(bid.toMap());
  }

  Future<void> selectBid(String requestId, String driverId, double price) async {
    await _db.ref('rideRequests/$requestId').update({
      'driverId': driverId,
      'finalPrice': price,
      'status': RideStatus.assigned.name,
    });
  }

  // Driver operations
  Future<void> updateDriverLocation(String driverId, double lat, double lng) async {
    await _db.ref('driversOnline/$driverId').set({
      'lat': lat,
      'lng': lng,
      'lastSeen': DateTime.now().toIso8601String(),
    });
  }

  Stream<Map<String, dynamic>> getOnlineDrivers(String officeId) {
    // This would ideally be filtered by officeId in a real app
    // For now, we'll listen to all and filter in UI or use a better schema
    return _db.ref('driversOnline').onValue.map((event) {
      if (event.snapshot.value == null) return {};
      return Map<String, dynamic>.from(event.snapshot.value as Map);
    });
  }
}
