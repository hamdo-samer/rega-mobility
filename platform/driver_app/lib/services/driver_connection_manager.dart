import 'dart:async';

import 'package:driver_app/driver_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_geofire/flutter_geofire.dart';
import 'package:geolocator/geolocator.dart';

class DriverConnectionManager extends ChangeNotifier {
  DriverConnectionManager._();

  static final DriverConnectionManager instance = DriverConnectionManager._();

  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<DatabaseEvent>? _rideStatusSubscription;
  DatabaseReference? _newRideStatusReference;
  String? _lastOpenedRideRequestId;
  String? _pendingRideRequestId;
  bool _isOnline = false;
  DateTime? _onlineStartedAt;
  Duration _onlineDuration = Duration.zero;
  double _totalKm = 0;
  Position? _lastDistancePosition;

  bool get isOnline => _isOnline;
  String? get pendingRideRequestId => _pendingRideRequestId;
  Duration get onlineDuration {
    final startedAt = _onlineStartedAt;
    if (_isOnline && startedAt != null) {
      return _onlineDuration + DateTime.now().difference(startedAt);
    }
    return _onlineDuration;
  }

  double get totalKm => _totalKm;

  void attachNavigator(GlobalKey<NavigatorState> navigatorKey) {}

  String? consumePendingRideRequestId() {
    final value = _pendingRideRequestId;
    _pendingRideRequestId = null;
    return value;
  }

  Future<bool> goOnline() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return false;
    }

    final statusSnapshot = await FirebaseDatabase.instance
        .ref('allDrivers/$uid/status')
        .get();
    if (statusSnapshot.value?.toString() != 'approved') {
      return false;
    }

    final permissionReady = await _ensureLocationPermission();
    if (!permissionReady) {
      return false;
    }

    final currentPosition = await Geolocator.getCurrentPosition();
    driverLivePosition = currentPosition;
    _lastDistancePosition = currentPosition;

    Geofire.initialize('liveDrivers');
    await Geofire.setLocation(
      uid,
      currentPosition.latitude,
      currentPosition.longitude,
    );

    _newRideStatusReference = FirebaseDatabase.instance.ref(
      'allDrivers/$uid/newRideStatus',
    );
    await _newRideStatusReference!.set('waiting');
    await _listenForRideRequests();
    _listenForLocationUpdates(uid);

    if (!_isOnline) {
      _onlineStartedAt = DateTime.now();
    }
    _isOnline = true;
    _notifyListenersSafely();
    return true;
  }

  Future<void> goOffline() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await Geofire.removeLocation(uid);
    }

    await _rideStatusSubscription?.cancel();
    _rideStatusSubscription = null;
    _lastOpenedRideRequestId = null;
    await _newRideStatusReference?.remove();
    _newRideStatusReference = null;
    await _positionSubscription?.cancel();
    _positionSubscription = null;

    final startedAt = _onlineStartedAt;
    if (startedAt != null) {
      _onlineDuration += DateTime.now().difference(startedAt);
    }
    _onlineStartedAt = null;
    _isOnline = false;
    _notifyListenersSafely();
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled.');
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return false;
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> _listenForRideRequests() async {
    await _rideStatusSubscription?.cancel();
    _rideStatusSubscription = _newRideStatusReference?.onValue.listen((event) {
      final rideStatusValue = event.snapshot.value?.toString();
      if (rideStatusValue == null ||
          rideStatusValue.isEmpty ||
          rideStatusValue == 'waiting' ||
          rideStatusValue == 'accepted' ||
          rideStatusValue == 'cancelled' ||
          rideStatusValue == 'timeout' ||
          rideStatusValue == _lastOpenedRideRequestId) {
        return;
      }

      _lastOpenedRideRequestId = rideStatusValue;
      _pendingRideRequestId = rideStatusValue;
      _notifyListenersSafely();
    });
  }

  void _listenForLocationUpdates(String uid) {
    _positionSubscription ??= Geolocator.getPositionStream().listen((position) {
      final previous = _lastDistancePosition;
      if (previous != null) {
        final meters = Geolocator.distanceBetween(
          previous.latitude,
          previous.longitude,
          position.latitude,
          position.longitude,
        );
        if (meters > 5) {
          _totalKm += meters / 1000;
        }
      }

      _lastDistancePosition = position;
      driverLivePosition = position;
      if (_isOnline) {
        Geofire.setLocation(uid, position.latitude, position.longitude);
      }
      _notifyListenersSafely();
    });
  }

  void _notifyListenersSafely() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      notifyListeners();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}
