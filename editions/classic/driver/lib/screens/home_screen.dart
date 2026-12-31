import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_geofire/flutter_geofire.dart';
import 'package:geolocator_android/geolocator_android.dart';

// ملفات المشروع
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:rega_driver_app/pushNotifications/push_notification_system.dart';

const String mapStyleCustom = '''
[
  {"elementType": "geometry","stylers": [{"color": "#0D1F22"}]},
  {"elementType": "labels.text.fill","stylers": [{"color": "#C6A75E"}]},
  {"elementType": "labels.text.stroke","stylers": [{"color": "#0D1F22"}]},
  {"featureType": "administrative","elementType": "geometry.stroke","stylers": [{"color": "#C6A75E"}, {"weight": 1}]},
  {"featureType": "poi","stylers": [{"visibility": "off"}]},
  {"featureType": "road","elementType": "geometry","stylers": [{"color": "#1A3A3E"}]},
  {"featureType": "road.highway","elementType": "geometry","stylers": [{"color": "#C6A75E"}, {"weight": 2}]},
  {"featureType": "road.highway","elementType": "labels.text.fill","stylers": [{"color": "#FFFFFF"}]},
  {"featureType": "transit","stylers": [{"visibility": "off"}]},
  {"featureType": "water","elementType": "geometry","stylers": [{"color": "#050B0C"}]}
]
''';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomePageState();
}

class _HomePageState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final Completer<GoogleMapController> _controllerGoogleMap =
      Completer<GoogleMapController>();
  GoogleMapController? controllerGoogleMap;
  Position? currentPositionOfDriver;
  StreamSubscription<Position>? positionStream;
  StreamSubscription<DatabaseEvent>? rideRequestSubscription;

  bool isDriverOnline = false;
  Color statusColor = Colors.red;
  double driverRotation = 0;

  PushNotificationSystem notificationSystem = PushNotificationSystem();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    notificationSystem.generateAndSaveToken();
    notificationSystem.listenForNewNotifications(context);
    getCurrentLiveLocationOfDriver();
  }

  getCurrentLiveLocationOfDriver() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      currentPositionOfDriver = position;
      driverRotation = position.heading;
    });

    LatLng latLngAdapter = LatLng(position.latitude, position.longitude);
    CameraPosition cameraPosition = CameraPosition(
      target: latLngAdapter,
      zoom: 16,
    );

    if (controllerGoogleMap != null) {
      controllerGoogleMap!.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition),
      );
    }
  }

  updateDriverLocationAtRealtime() {
    LocationSettings locationSettings;

    if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
        intervalDuration: const Duration(seconds: 1),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationText: "REGA Driver App is running in background",
          notificationTitle: "Location Service Active",
          enableWakeLock: true,
        ),
      );
    } else {
      locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
      );
    }

    positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            if (isDriverOnline) {
              setState(() {
                currentPositionOfDriver = position;
                driverRotation = position.heading;
              });

              String uid = FirebaseAuth.instance.currentUser!.uid;
              Geofire.setLocation(uid, position.latitude, position.longitude);

              DatabaseReference onlineRef = FirebaseDatabase.instance
                  .ref()
                  .child("driversOnline")
                  .child(uid);
              onlineRef.update({
                "latitude": position.latitude.toString(),
                "longitude": position.longitude.toString(),
                "heading": position.heading.toString(),
                "last_updated": ServerValue.timestamp,
              });
            }
          },
        );
  }

  void goOnlineNow() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    // تحديث الحالة في سجل السائق
    await FirebaseDatabase.instance.ref().child("drivers").child(uid).update({
      "status": "online",
    });

    DatabaseReference driverRef = FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid);

    DataSnapshot snapshot = await driverRef.get();

    if (snapshot.value != null) {
      Map driverData = snapshot.value as Map;

      DatabaseReference onlineRef = FirebaseDatabase.instance
          .ref()
          .child("driversOnline")
          .child(uid);

      onlineRef.onDisconnect().remove();

      Geofire.initialize("driversOnline");
      await Geofire.setLocation(
        uid,
        currentPositionOfDriver!.latitude,
        currentPositionOfDriver!.longitude,
      );

      await onlineRef.update({
        "id": uid,
        "car_type": driverData["car_type"] ?? "car-x",
        "last_updated": ServerValue.timestamp,
      });

      updateDriverLocationAtRealtime();

      // الاستماع لطلبات الرحلات الجديدة مع مراعاة اللغات والمطابقة الدقيقة
      rideRequestSubscription = FirebaseDatabase.instance
          .ref()
          .child("rideRequests")
          .orderByChild("status")
          .equalTo("searching")
          .onChildAdded
          .listen(
            (event) {
              if (event.snapshot.value != null) {
                // 1. تحويل البيانات لـ Map بشكل آمن
                final dynamic rawData = event.snapshot.value;
                if (rawData is Map) {
                  Map data = rawData;

                  // 2. جلب نوع السيارة من بيانات السائق وبيانات الطلب (تحويل لنص صغير وحذف المسافات)
                  // نستخدم toString() لضمان عدم حدوث خطأ النوع (Type Error)
                  String driverCarType = (driverData["car_type"] ?? "car-x")
                      .toString()
                      .toLowerCase()
                      .trim();

                  String requestedCarType = (data["carType"] ?? "")
                      .toString()
                      .toLowerCase()
                      .trim();

                  debugPrint("🔔 طلب جديد: ${event.snapshot.key}");
                  debugPrint(
                    "🚕 نوع السائق: $driverCarType | 📱 المطلوب: $requestedCarType",
                  );

                  // 3. التحقق من مطابقة نوع السيارة
                  if (requestedCarType == driverCarType) {
                    debugPrint(
                      "✅ تطابق النوع! يتم الآن استدعاء نظام الإشعارات...",
                    );

                    // استدعاء نظام الإشعارات الذي سيتكفل بإظهار النافذة باللغة الصحيحة
                    notificationSystem.retrieveRideRequestInfo(
                      event.snapshot.key!,
                      context,
                    );
                  } else {
                    debugPrint("Skipping: Car type mismatch.");
                  }
                }
              }
            },
            onError: (error) {
              debugPrint("⚠️ خطأ في استقبال الطلبات: $error");
            },
          );
    }
  }

  void goOfflineNow() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseDatabase.instance.ref().child("drivers").child(uid).update({
      "status": "offline",
    });
    await FirebaseDatabase.instance
        .ref()
        .child("driversOnline")
        .child(uid)
        .remove();

    positionStream?.cancel();
    rideRequestSubscription?.cancel();
  }

  toggleDriverStatus() async {
    final locale = AppLocalizations.of(context)!;
    String uid = FirebaseAuth.instance.currentUser!.uid;

    // جلب البيانات من الجذر مباشرة كما في لقطة الشاشة الخاصة بك
    DataSnapshot snapshot = await FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid)
        .get();

    if (snapshot.exists) {
      Map driverData = snapshot.value as Map;

      // فحص التوثيق (isVerified)
      String verified = driverData["isVerified"].toString();

      if (verified == "false" || verified == "pending") {
        _showErrorSnackBar(locale.verification_pending);
        return;
      }

      // فحص المحفظة
      double wallet =
          double.tryParse(driverData["wallet_balance"]?.toString() ?? "0.0") ??
          0.0;

      if (wallet < -20.0) {
        _showErrorSnackBar("${locale.insufficient_balance}");
        return;
      }

      if (!isDriverOnline) {
        goOnlineNow();
        setState(() {
          isDriverOnline = true;
          statusColor = Colors.green;
        });
      } else {
        goOfflineNow();
        setState(() {
          isDriverOnline = false;
          statusColor = Colors.red;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    positionStream?.cancel();
    rideRequestSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            padding: const EdgeInsets.only(top: 35),
            mapType: MapType.normal,
            myLocationEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            initialCameraPosition: const CameraPosition(
              target: LatLng(24.7136, 46.6753),
              zoom: 14,
            ),
            markers: currentPositionOfDriver == null
                ? {}
                : {
                    Marker(
                      markerId: const MarkerId("driverMarker"),
                      position: LatLng(
                        currentPositionOfDriver!.latitude,
                        currentPositionOfDriver!.longitude,
                      ),
                      rotation: driverRotation,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueAzure,
                      ),
                      anchor: const Offset(0.5, 0.5),
                    ),
                  },
            onMapCreated: (GoogleMapController controller) {
              _controllerGoogleMap.complete(controller);
              controllerGoogleMap = controller;
              controllerGoogleMap!.setMapStyle(mapStyleCustom);
              getCurrentLiveLocationOfDriver();
            },
          ),
          Positioned(
            top: 55,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => toggleDriverStatus(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      isDriverOnline ? locale.go_offline : locale.go_online,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 30,
            right: 20,
            child: FloatingActionButton(
              elevation: 5,
              backgroundColor: const Color(0xFF0D1F22),
              onPressed: () => getCurrentLiveLocationOfDriver(),
              child: const Icon(Icons.my_location, color: Color(0xFFC6A75E)),
            ),
          ),
        ],
      ),
    );
  }
}
