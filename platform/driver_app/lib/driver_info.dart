import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';

Position? driverLivePosition;

String nameOfDriver = "";
String phoneOfDriver = "";
String carType = "";
String carColor = "";
String carModel = "";
String carNumber = "";
String driverAccountStatus = "pending";

StreamSubscription<Position>? driverPositionInitialStreamSubscription;

final playerAudio = AudioPlayer();

int rideRequestTimeout = 25;

StreamSubscription<Position>? driverPositionStreamSubscriptionForTripStarted;
