import 'dart:async';
import 'dart:ui' as ui;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:users_app/user_info.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_geofire/flutter_geofire.dart';
import 'package:url_launcher/url_launcher.dart';

// استيراد المساعدات والموديلات
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/assistants/geofire_assistant.dart';
import 'package:users_app/models/active_nearby_available_driver.dart';
import 'package:users_app/helper/gmap_functions.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/mapStyleCustom.dart';
import 'package:users_app/map_info.dart';
import 'package:users_app/screens/search_dropoff_screen.dart';
import 'package:users_app/widgets/user_drawer.dart';

// استيراد المكونات (Widgets)
import 'package:users_app/widgets/requesting_widget.dart';
import 'package:users_app/widgets/driver_info_panel.dart';
import 'package:users_app/widgets/searching_widget.dart';
import 'package:users_app/widgets/ride_request_panel.dart';
import 'package:users_app/screens/chat_screen.dart';
import 'package:users_app/widgets/rating_dialog.dart';
import 'package:users_app/widgets/vehicle_selection_sheet.dart';
import 'package:users_app/widgets/driver_bids_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final Completer<GoogleMapController> controllerGMapCompleter =
      Completer<GoogleMapController>();
  GoogleMapController? controllerGMapInstance;
  final GlobalKey<ScaffoldState> sKey = GlobalKey<ScaffoldState>();

  Position? userLivePosition;
  Set<Polyline> polylinesSet = {};
  Set<Marker> markersSet = {};
  double mapBottomPadding = 130;

  bool activeNearbyDriverKeysLoaded = false;
  BitmapDescriptor? carIconEconomy, carIconSport, carIconVan, carIconFamily;

  String stateOfApp = "normal";
  DatabaseReference? referenceRideRequest;
  Map? acceptedDriverData;
  StreamSubscription<DatabaseEvent>? _rideStatusSubscription;
  StreamSubscription<DatabaseEvent>? _rideBidsSubscription;

  late StreamSubscription<List<ConnectivityResult>> connectivitySubscription;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _handleConnectivityChange,
    );
    _restoreActiveTrip();
  }

  @override
  void dispose() {
    connectivitySubscription.cancel();
    _rideStatusSubscription?.cancel();
    _rideBidsSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    createActiveNearbyDriverIconMarker();
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
    );
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();
  }

  void createActiveNearbyDriverIconMarker() async {
    try {
      final Uint8List economyBytes = await getBytesFromAsset(
        "assets/images/uberx.png",
        150,
      );
      final Uint8List sportBytes = await getBytesFromAsset(
        "assets/images/sportscar.png",
        150,
      );
      final Uint8List vanBytes = await getBytesFromAsset(
        "assets/images/uberSUV.png",
        150,
      );
      final Uint8List familyBytes = await getBytesFromAsset(
        "assets/images/uberxl.png",
        150,
      );

      setState(() {
        carIconEconomy = BitmapDescriptor.fromBytes(economyBytes);
        carIconSport = BitmapDescriptor.fromBytes(sportBytes);
        carIconVan = BitmapDescriptor.fromBytes(vanBytes);
        carIconFamily = BitmapDescriptor.fromBytes(familyBytes);
      });
      updateNearestOnlineDriverMarkerOnMap();
    } catch (e) {
      debugPrint("Error resizing markers: $e");
    }
  }

  void resetApp() {
    _rideStatusSubscription?.cancel();
    _rideStatusSubscription = null;
    _rideBidsSubscription?.cancel();
    _rideBidsSubscription = null;
    setState(() {
      polylinesSet.clear();
      markersSet.removeWhere(
        (m) =>
            m.markerId.value == "pickupID" || m.markerId.value == "dropOffID",
      );
      stateOfApp = "normal";
      referenceRideRequest = null;
    });
    Provider.of<ManageInfo>(
      context,
      listen: false,
    ).updateDropOffLocationAddress(null);
  }

  void displaySnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        backgroundColor: const Color(0xFF0D1F22),
      ),
    );
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.none) && mounted) {
      displaySnackBar(AppLocalizations.of(context)!.noInternet);
    }
  }

  void updateNearestOnlineDriverMarkerOnMap() {
    if (!mounted) return;
    setState(() {
      markersSet.removeWhere((m) => m.markerId.value.contains("driver"));
      for (ActiveNearbyAvailableDriver eachDriver
          in GeoFireAssistant.activeNearbyAvailableDriversList) {
        LatLng eachDriverLocation = LatLng(
          eachDriver.locationLatitude!,
          eachDriver.locationLongitude!,
        );
        BitmapDescriptor? iconToDisplay;
        String type = (eachDriver.carType ?? "").toLowerCase();
        if (type == "economy" || type == "car-x") {
          iconToDisplay = carIconEconomy;
        } else if (type == "sports" || type == "sportscar")
          iconToDisplay = carIconSport;
        else if (type == "vip" || type == "ubersuv")
          iconToDisplay = carIconVan;
        else if (type == "family" || type == "uberxl")
          iconToDisplay = carIconFamily;
        else
          iconToDisplay = carIconEconomy;

        markersSet.add(
          Marker(
            markerId: MarkerId("driver${eachDriver.driverId}"),
            position: eachDriverLocation,
            icon:
                iconToDisplay ??
                BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure,
                ),
            rotation: 360,
          ),
        );
      }
    });
  }

  void initializeGeoFireListener() {
    Geofire.initialize("driversOnline");
    Geofire.queryAtLocation(
      userLivePosition!.latitude,
      userLivePosition!.longitude,
      15,
    )!.listen((map) {
      if (map != null) {
        var callBack = map['callBack'];
        switch (callBack) {
          case "onKeyEntered":
            ActiveNearbyAvailableDriver nearbyDriver =
                ActiveNearbyAvailableDriver();
            nearbyDriver.driverId = map['key'];
            nearbyDriver.locationLatitude = map['latitude'];
            nearbyDriver.locationLongitude = map['longitude'];
            FirebaseDatabase.instance
                .ref()
                .child("drivers")
                .child(nearbyDriver.driverId!)
                .get()
                .then((snap) {
                  if (snap.exists) {
                    Map driverData = snap.value as Map;
                    nearbyDriver.carType = (driverData["car_type"] ?? "economy")
                        .toString()
                        .toLowerCase();
                    GeoFireAssistant.activeNearbyAvailableDriversList.add(
                      nearbyDriver,
                    );
                    if (activeNearbyDriverKeysLoaded) {
                      updateNearestOnlineDriverMarkerOnMap();
                    }
                  }
                });
            break;
          case "onKeyExited":
            GeoFireAssistant.deleteOfflineDriverFromList(map['key']);
            updateNearestOnlineDriverMarkerOnMap();
            break;
          case "onKeyMoved":
            ActiveNearbyAvailableDriver nearbyDriver =
                ActiveNearbyAvailableDriver();
            nearbyDriver.driverId = map['key'];
            nearbyDriver.locationLatitude = map['latitude'];
            nearbyDriver.locationLongitude = map['longitude'];
            GeoFireAssistant.updateActiveNearbyAvailableDriverLocation(
              nearbyDriver,
            );
            updateNearestOnlineDriverMarkerOnMap();
            break;
          case "onQueryReady":
            activeNearbyDriverKeysLoaded = true;
            updateNearestOnlineDriverMarkerOnMap();
            break;
        }
      }
    });
  }

  Future<void> _restoreActiveTrip() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final db = FirebaseDatabase.instance.ref().child("rideRequests");
    final snapshot = await db.orderByChild("riderId").equalTo(user.uid).once();
    if (snapshot.snapshot.value != null) {
      Map data = snapshot.snapshot.value as Map;
      data.forEach((key, value) {
        if (value['status'] != 'ended' &&
            value['status'] != 'cancelled' &&
            value['dropoff'] != null) {
          setState(() {
            referenceRideRequest = FirebaseDatabase.instance
                .ref()
                .child("rideRequests")
                .child(key);
            if (value['status'] == 'searching') {
              stateOfApp = "requesting";
            } else if (value['status'] == 'accepted') {
              stateOfApp = "accepted";
              acceptedDriverData = value['driver_details'];
            }
          });
          listenToRideRequestStatus();
        }
      });
    }
  }

  void listenToRideRequestStatus() {
    _rideStatusSubscription?.cancel();
    _rideStatusSubscription = referenceRideRequest!.onValue.listen((event) {
      if (event.snapshot.value == null) return;
      var data = event.snapshot.value as Map;
      if (data['status'] == 'accepted') {
        setState(() {
          stateOfApp = "accepted";
          acceptedDriverData = data['driver_details'];
        });
      } else if (data['status'] == 'tripStarted')
        setState(() => stateOfApp = "tripStarted");
      else if (data['status'] == 'arrived')
        setState(() => stateOfApp = "arrived");
      else if (data['status'] == 'ended')
        _showRatingDialog();
      else if (data['status'] == 'cancelled') {
        displaySnackBar(AppLocalizations.of(context)!.rideCancelled);
        resetApp();
        obtainUserCurrentPosition();
      }
    });
  }

  void _showPhoneRequiredDialog() {
    final locale = AppLocalizations.of(context)!;
    TextEditingController phoneEntryController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // يجب إدخال الرقم للمتابعة
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D1F22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          locale.phoneNumber,
          style: const TextStyle(color: Color(0xFFC6A75E)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.errorPhone,
              style: const TextStyle(color: Colors.white70),
            ), // رسالة توضيحية من الترجمة
            const SizedBox(height: 15),
            TextField(
              controller: phoneEntryController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "05xxxxxxx",
                hintStyle: const TextStyle(color: Colors.white24),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC6A75E)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(locale.back),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC6A75E),
            ),
            onPressed: () async {
              String p = phoneEntryController.text.trim();
              if (p.length > 8) {
                // حفظ الرقم في Firebase فوراً باستخدام الرابط المباشر
                await FirebaseDatabase.instanceFor(
                      app: Firebase.app(),
                      databaseURL:
                          "https://demo-ride-local-default-rtdb.firebaseio.com/",
                    )
                    .ref()
                    .child("users")
                    .child(FirebaseAuth.instance.currentUser!.uid)
                    .update({"phone": p});

                phoneOfUser = p; // تحديث المتغير العالمي
                if (!mounted) return;
                Navigator.pop(context);
                _onDestinationSelected(); // إعادة تشغيل عملية الطلب بعد توفر الرقم
              }
            },
            child: Text(
              locale.next,
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void cancelRideRequest() {
    _rideStatusSubscription?.cancel();
    _rideStatusSubscription = null;
    _rideBidsSubscription?.cancel();
    _rideBidsSubscription = null;
    if (referenceRideRequest != null) {
      referenceRideRequest!.remove();
      referenceRideRequest = null;
    }
    resetApp();
    obtainUserCurrentPosition();
  }

  Future<void> obtainUserCurrentPosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
    userLivePosition = position;
    LatLng latLng = LatLng(
      userLivePosition!.latitude,
      userLivePosition!.longitude,
    );
    setState(() {
      markersSet.add(
        Marker(
          markerId: const MarkerId("userLocation"),
          position: latLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(45.0),
        ),
      );
    });
    controllerGMapInstance?.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: latLng, zoom: 16)),
    );
    final address =
        await GMapFunctions.getHumanReadableAddressFromGeoGraphicCoOrdinates(
          position,
          context,
        );
    if (mounted) {
      Provider.of<ManageInfo>(
        context,
        listen: false,
      ).updatePickUpLocationAddress(address);
    }
    initializeGeoFireListener();
  }

  Future<void> _navigateToSearch() async {
    var response = await Navigator.push(
      context,
      MaterialPageRoute(builder: (c) => const SearchDropOffLocationScreen()),
    );
    if (response == "obtained") {
      await _onDestinationSelected();
    } else {
      resetApp();
    }
  }

  Future<void> _onDestinationSelected() async {
    // 🔍 التأكد من وجود رقم الهاتف في بيانات المستخدم الحالية
    // إذا كان المسمى عندك مختلف، تأكد من استدعاء المتغير الصحيح من user_info.dart
    if (FirebaseAuth.instance.currentUser != null && (phoneOfUser.isEmpty)) {
      _showPhoneRequiredDialog();
      return;
    }

    var manageInfo = Provider.of<ManageInfo>(context, listen: false);
    if (manageInfo.userPickUpLocation == null ||
        manageInfo.userDropOffLocation == null) {
      return;
    }

    final p1 = LatLng(
      manageInfo.userPickUpLocation!.latPosition!,
      manageInfo.userPickUpLocation!.lngPosition!,
    );
    final p2 = LatLng(
      manageInfo.userDropOffLocation!.latPosition!,
      manageInfo.userDropOffLocation!.lngPosition!,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFC6A75E)),
      ),
    );

    final routeDetails = await GMapFunctions.getRouteDetails(p1, p2, context);
    if (!mounted) return;
    Navigator.pop(context);

    if (routeDetails != null) {
      _fitMapToPolyline(p1, p2); // تأكد أن هذه الدالة موجودة تحت ولا تحذفها

      var response = await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (c) => VehicleSelectionSheet(
          distance: routeDetails.distanceText,
          duration: routeDetails.durationText,
          onVehicleSelected: (index) => Navigator.pop(c, index),
        ),
      );

      if (response != null) {
        _saveRideRequest(
          routeDetails,
          response as int,
        ); // تأكد أن هذه الدالة موجودة تحت
      } else {
        resetApp();
      }
    }
  }

  void _saveRideRequest(RouteDetails rd, int index) {
    final user = FirebaseAuth.instance.currentUser;
    final manageInfo = Provider.of<ManageInfo>(context, listen: false);

    if (user == null) return;

    if (manageInfo.userPickUpLocation == null ||
        manageInfo.userDropOffLocation == null) {
      displaySnackBar("يرجى تحديد موقع الانطلاق والوجهة");
      return;
    }

    final p1 = manageInfo.userPickUpLocation!;
    final p2 = manageInfo.userDropOffLocation!;

    // 1. المرجع مع الرابط المباشر
    referenceRideRequest = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://demo-ride-local-default-rtdb.firebaseio.com/",
    ).ref().child("rideRequests").push();

    // 2. تعديل طريقة قراءة العنوان لتناسب ملف البحث الخاص بك
    // هنا نستخدم userAddressInReadableFormat لأنه الحقل الذي يتم تعبئته في ملف البحث
    String pickupAddress =
        p1.userAddressInReadableFormat ?? p1.placeName ?? "موقع غير محدد";
    String dropoffAddress =
        p2.userAddressInReadableFormat ?? p2.placeName ?? "---";

    Map<String, dynamic> rideMap = {
      "status": "searching",
      "riderId": user.uid,
      "sourceApp": "rider",
      "accountType": "rider",
      "adminMeta": {
        "createdByApp": "rega_user_app",
        "requestChannel": "mobile",
      },
      "pickup": {
        "lat": p1.latPosition.toString(),
        "lng": p1.lngPosition.toString(),
        "address": pickupAddress, // القيمة المستخلصة أعلاه
      },
      "dropoff": {
        "lat": p2.latPosition.toString(),
        "lng": p2.lngPosition.toString(),
        "address": dropoffAddress, // القيمة المستخلصة أعلاه
      },
      "carType": (index == 0)
          ? "economy"
          : (index == 1)
          ? "vip"
          : (index == 2)
          ? "business"
          : "sports",
      "createdAt": DateTime.now().millisecondsSinceEpoch.toString(),
      "rider_profile": {
        "name": nameOfUser,
        "phone": phoneOfUser,
        "email": emailOfUser,
      },
    };

    // 3. الإرسال
    referenceRideRequest!
        .set(rideMap)
        .then((value) {
          debugPrint("✅ تم إنشاء الطلب بنجاح بالعناوين الصحيحة!");
        })
        .catchError((error) {
          debugPrint("❌ فشل الإرسال: $error");
        });

    // 4. الاستماع للعروض
    _rideBidsSubscription?.cancel();
    _rideBidsSubscription = referenceRideRequest!.child("bids").onValue.listen((event) {
      if (event.snapshot.value != null && stateOfApp == "requesting") {
        setState(() => stateOfApp = "showingBids");
      }
    });

    setState(() => stateOfApp = "requesting");
    listenToRideRequestStatus();
  }

  void _acceptThisDriverBid(Map bidData) {
    referenceRideRequest!.update({
      "status": "accepted",
      "driverId": bidData["driverId"],
      "acceptedAt": ServerValue.timestamp,
      "driver_details": {
        "name": bidData["driverName"],
        "phone": bidData["driverPhone"],
        "car_details": bidData["carDetails"],
        "bid_amount": bidData["bidAmount"],
      },
    });
    setState(() {
      stateOfApp = "accepted";
      acceptedDriverData = bidData;
    });
  }

  void _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  void _fitMapToPolyline(LatLng p1, LatLng p2) {
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        p1.latitude < p2.latitude ? p1.latitude : p2.latitude,
        p1.longitude < p2.longitude ? p1.longitude : p2.longitude,
      ),
      northeast: LatLng(
        p1.latitude > p2.latitude ? p1.latitude : p2.latitude,
        p1.longitude > p2.longitude ? p1.longitude : p2.longitude,
      ),
    );
    controllerGMapInstance?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  void _showRatingDialog() {
    if (referenceRideRequest == null) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => RatingDialog(
        rideRequestId: referenceRideRequest!.key!,
        onSubmitted: () {
          Navigator.pop(c);
          resetApp();
          obtainUserCurrentPosition();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ تم استخدام locale هنا لضبط نصوص الواجهة
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      key: sKey,
      drawer: const UserDrawer(),
      body: Stack(
        children: [
          GoogleMap(
            padding: EdgeInsets.only(bottom: mapBottomPadding),
            myLocationEnabled: false,
            zoomControlsEnabled: false,
            polylines: polylinesSet,
            markers: markersSet,
            initialCameraPosition: defaultLocation,
            onMapCreated: (controller) {
              controllerGMapInstance = controller;
              controllerGMapCompleter.complete(controllerGMapInstance);
              controllerGMapInstance!.setMapStyle(mapStyleCustom);
              obtainUserCurrentPosition();
            },
          ),

          if (stateOfApp == "normal") ...[
            SearchingWidget(
              onMenuTap: () => sKey.currentState!.openDrawer(),
              onTapSearch: _navigateToSearch,
            ),
            RideRequestPanel(onRequestRide: _navigateToSearch),
          ],

          if (stateOfApp == "requesting")
            RequestingWidget(onCancel: cancelRideRequest),

          if (stateOfApp == "showingBids")
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: DriverBidsList(
                rideRequestRef: referenceRideRequest!,
                onAcceptBid: (bid) => _acceptThisDriverBid(bid),
              ),
            ),

          if (["accepted", "tripStarted", "arrived"].contains(stateOfApp) &&
              acceptedDriverData != null)
            DriverInfoPanel(
              driverData: acceptedDriverData!,
              onChat: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (c) =>
                      ChatScreen(rideRequestId: referenceRideRequest!.key!),
                ),
              ),
              onCall: () => _makePhoneCall(acceptedDriverData!['phone'] ?? ""),
              onConfirmPayment: () {
                referenceRideRequest!.child("payment_confirmed").set(true);
                referenceRideRequest!.child("status").set("ended");
              },
            ),

          Positioned(
            bottom: stateOfApp == "normal" ? 115 : 240,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              tooltip: locale
                  .currentBalance, // ✅ مثال لاستخدام locale لإزالة التحذير
              backgroundColor: const Color(0xFF0D1F22),
              onPressed: obtainUserCurrentPosition,
              child: const Icon(Icons.my_location, color: Color(0xFFC6A75E)),
            ),
          ),
        ],
      ),
    );
  }
}
