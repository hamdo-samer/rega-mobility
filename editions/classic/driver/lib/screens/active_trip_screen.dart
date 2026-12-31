import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:rega_driver_app/l10n/app_localizations.dart';
import 'package:rega_driver_app/widgets/fare_amount_dialog.dart';

class ActiveTripScreen extends StatefulWidget {
  final String rideRequestId;
  const ActiveTripScreen({super.key, required this.rideRequestId});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  GoogleMapController? mapController;
  final Completer<GoogleMapController> _controllerGoogleMap =
      Completer<GoogleMapController>();

  String tripStatus = "accepted"; // accepted -> arrived -> tripStarted -> ended
  Color buttonColor = Colors.green;

  Map? rideDetails;
  Position? currentPosition;
  StreamSubscription<Position>? positionStream;
  StreamSubscription<DatabaseEvent>? paymentSubscription;
  StreamSubscription<List<ConnectivityResult>>? connectivityStream;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    _fetchRideDetails();
    _startLocationUpdates();
    _listenForPayment();
    _checkConnectivity();
  }

  void _checkConnectivity() {
    connectivityStream = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      if (mounted) {
        setState(() {
          isOffline = results.contains(ConnectivityResult.none);
        });
      }
    });
  }

  void _fetchRideDetails() {
    FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.rideRequestId)
        .onValue
        .listen((event) {
          if (event.snapshot.value != null && mounted) {
            setState(() {
              rideDetails = event.snapshot.value as Map;
              tripStatus = rideDetails!["status"] ?? "accepted";
              _updateButtonState();
            });
          }
        });
  }

  void _updateButtonState() {
    if (tripStatus == "accepted") {
      buttonColor = Colors.green;
    } else if (tripStatus == "arrived") {
      buttonColor = Colors.blue;
    } else if (tripStatus == "tripStarted") {
      buttonColor = Colors.red;
    } else if (tripStatus == "ended") {
      buttonColor = Colors.grey;
    }
  }

  String _getButtonTitle(BuildContext context) {
    if (tripStatus == "accepted") return AppLocalizations.of(context)!.arrived;
    if (tripStatus == "arrived")
      return AppLocalizations.of(context)!.start_trip;
    if (tripStatus == "tripStarted")
      return AppLocalizations.of(context)!.end_trip;
    return AppLocalizations.of(context)!.finish_trip;
  }

  void _listenForPayment() {
    paymentSubscription = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.rideRequestId)
        .child("payment")
        .onValue
        .listen((event) {
          if (event.snapshot.value != null && mounted) {
            Map paymentData = event.snapshot.value as Map;
            if (paymentData["status"] == "success") {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.payment_received),
                ),
              );
              Navigator.pop(context);
            }
          }
        });
  }

  void _startLocationUpdates() {
    positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
          ),
        ).listen((Position position) {
          currentPosition = position;
        });
  }

  // ✅ الدالة المالية: حساب العمولة وتوزيع المبالغ
  void _finishTripFinancialLogic() async {
    if (rideDetails == null) return;

    // 1. جلب البيانات الأساسية
    double totalFare =
        double.tryParse(rideDetails!["fareAmount"].toString()) ?? 0.0;
    double commissionRate = 0.20; // نسبة التطبيق 20%
    double appCommission = totalFare * commissionRate;
    double driverNet = totalFare - appCommission;
    String paymentMethod = rideDetails!["payment_method"] ?? "cash";
    String uid = FirebaseAuth.instance.currentUser!.uid;

    DatabaseReference driverRef = FirebaseDatabase.instance
        .ref()
        .child("drivers")
        .child(uid);
    DatabaseReference adminRef = FirebaseDatabase.instance.ref().child(
      "admin_earnings",
    );

    try {
      // 2. تحديث إجمالي أرباح السائق (صافي الربح)
      await driverRef.child("total_earnings").runTransaction((Object? post) {
        double current = (post as double?) ?? 0.0;
        return Transaction.success(current + driverNet);
      });

      // 3. خصم العمولة من محفظة السائق إذا كانت الرحلة "كاش"
      if (paymentMethod == "cash") {
        await driverRef.child("wallet_balance").runTransaction((Object? post) {
          double current = (post as double?) ?? 0.0;
          return Transaction.success(current - appCommission);
        });
      }

      // 4. إضافة الربح لخزينة الأدمن (صاحب التطبيق)
      await adminRef.child("total_profit").runTransaction((Object? post) {
        double current = (post as double?) ?? 0.0;
        return Transaction.success(current + appCommission);
      });

      // 5. حفظ الرحلة في سجل التاريخ (History)
      await driverRef.child("trips").push().set({
        "fareAmount": totalFare,
        "commission": appCommission,
        "net": driverNet,
        "pickupAddress": rideDetails!["pickupAddress"],
        "dropOffAddress": rideDetails!["dropOffAddress"],
        "payment_method": paymentMethod,
        "userName": rideDetails!["userName"],
        "timestamp": ServerValue.timestamp,
      });

      // 6. تسجيل المعاملة في سجل الأرباح (للرسم البياني مستقبلاً)
      await driverRef.child("earnings_history").push().set({
        "amount": driverNet,
        "description": "Trip Fare (Net)",
        "timestamp": ServerValue.timestamp,
        "type": "trip",
      });
    } catch (e) {
      debugPrint("Financial Logic Error: $e");
    }
  }

  void _onButtonPressed() async {
    DatabaseReference reqRef = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.rideRequestId);

    if (tripStatus == "accepted") {
      await reqRef.update({"status": "arrived"});
    } else if (tripStatus == "arrived") {
      await reqRef.update({"status": "tripStarted"});
    } else if (tripStatus == "tripStarted") {
      // ✅ 1. استخراج الأرقام من بيانات الرحلة
      double total =
          double.tryParse(rideDetails?["fareAmount"]?.toString() ?? "0") ?? 0.0;
      double comm = total * 0.20; // نسبة العمولة 20%
      double net = total - comm;

      // ✅ 2. إظهار الفاتورة للسائق (BottomSheet)
      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withOpacity(0.8), // تعتيم الخلفية
          builder: (c) => FareAmountDialog(
            totalFare: total,
            commission: comm,
            driverNet: net,
          ),
        ).then((value) async {
          // ✅ 3. يتم التنفيذ بعد إغلاق الفاتورة بالضغط على زر "إتمام"

          // تنفيذ العمليات المالية في Firebase
          _finishTripFinancialLogic();

          // تحديث حالة الرحلة إلى منتهية
          await reqRef.update({"status": "ended"});

          // إزالة الرحلة النشطة من ملف السائق
          String uid = FirebaseAuth.instance.currentUser!.uid;
          await FirebaseDatabase.instance
              .ref()
              .child("drivers")
              .child(uid)
              .child("activeTripId")
              .remove();

          // إيقاف بث الموقع
          positionStream?.cancel();

          // العودة للشاشة الرئيسية
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    }
  }

  void _openGoogleMaps() async {
    if (rideDetails == null) return;
    double lat;
    double lng;
    if (tripStatus == "accepted") {
      lat = double.parse(rideDetails!["pickup"]["lat"].toString());
      lng = double.parse(rideDetails!["pickup"]["lng"].toString());
    } else {
      lat = double.parse(rideDetails!["dropoff"]["lat"].toString());
      lng = double.parse(rideDetails!["dropoff"]["lng"].toString());
    }

    String googleUrl =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    Uri uri = Uri.parse(googleUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not open maps.')));
    }
  }

  @override
  void dispose() {
    positionStream?.cancel();
    paymentSubscription?.cancel();
    connectivityStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.active_trip,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Color(0xFFC6A75E)),
      ),
      body: Column(
        children: [
          if (isOffline)
            Container(
              color: Colors.red,
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              child: Text(
                AppLocalizations.of(context)!.no_internet_trip,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  mapType: MapType.normal,
                  myLocationEnabled: true,
                  initialCameraPosition: const CameraPosition(
                    target: LatLng(24.7136, 46.6753),
                    zoom: 15,
                  ),
                  style:
                      '''[{"elementType": "geometry","stylers": [{"color": "#0D1F22"}]},{"elementType": "labels.text.fill","stylers": [{"color": "#C6A75E"}]}]''',
                  onMapCreated: (GoogleMapController controller) {
                    _controllerGoogleMap.complete(controller);
                    mapController = controller;
                  },
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0D1F22),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${AppLocalizations.of(context)!.rider}: ${rideDetails?["userName"] ?? AppLocalizations.of(context)!.loading}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "${AppLocalizations.of(context)!.location}: ${tripStatus == 'accepted' ? (rideDetails?["pickupAddress"] ?? '...') : (rideDetails?["dropOffAddress"] ?? '...')}",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: buttonColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  onPressed: _onButtonPressed,
                                  child: Text(
                                    _getButtonTitle(context),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (tripStatus != "ended") ...[
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 50,
                                width: 50,
                                child: IconButton(
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFC6A75E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.map,
                                    color: Colors.black,
                                  ),
                                  onPressed: _openGoogleMaps,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
