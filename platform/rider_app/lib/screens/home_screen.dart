import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_geofire/flutter_geofire.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/driver/driver_functions.dart';
import 'package:rider_app/brand_colors.dart';
import 'package:rider_app/helper/gmap_functions.dart';
import 'package:rider_app/helper/helper_functions.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/manageInfo/manage_info.dart';
import 'package:rider_app/mapStyleCustom.dart';
import 'package:rider_app/map_info.dart';
import 'package:rider_app/models/address.dart';
import 'package:rider_app/models/direction_details.dart';
import 'package:rider_app/models/driver_model.dart';
import 'package:rider_app/models/nearest_online_drivers.dart';
import 'package:rider_app/models/ride_request_model.dart';
import 'package:rider_app/screens/pushNotificationSystem/push_notification_system.dart';
import 'package:rider_app/screens/search_dropoff_location_screen.dart';
import 'package:rider_app/user_info.dart';
import 'package:rider_app/widgets/snackbar.dart';
import 'package:rider_app/widgets/trip_payment_dialog.dart';
import 'package:rider_app/widgets/user_drawer.dart';

import '../driver_info.dart';
import '../widgets/loading_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final Completer<GoogleMapController> controllerGMapCompleter =
      Completer<GoogleMapController>();
  GoogleMapController? controllerGMapInstance;
  double paddingFromBottomGMap = 0;
  Position? userLivePosition;

  BitmapDescriptor? customUserLocationIcon;
  BitmapDescriptor? pickupLocationIcon;
  BitmapDescriptor? destinationLocationIcon;
  Marker? userLocationMarker;

  Set<Marker> markerSet = {};

  bool drawerOpened = true;
  GlobalKey<ScaffoldState> scaffoldStateKey = GlobalKey<ScaffoldState>();

  HelperFunctions helperFunctions = HelperFunctions();

  double userLocationContainerHeight = 200;
  double carTypeContainerHeight = 0;
  double waitingForRideContainerHeight = 0;
  double tripAcceptedDetailsContainerHeight = 0;

  DirectionDetails? directionDetailsForTrip;
  List<LatLng> polylineLatLng = [];
  Set<Polyline> pSet = {};
  Set<Circle> cSet = {};

  bool onlineNearestDriversKeysLoaded = false;
  BitmapDescriptor? carIconForNearestDriver;

  String appState = "normal";

  DatabaseReference? rideRequestReference;

  List<NearestOnlineDrivers>? nearestOnlineDriversList;
  StreamSubscription? rideStatusListener;
  StreamSubscription? driverResponseSubscription;
  StreamSubscription? geoFireSubscription;
  Timer? timeoutTimer;
  late final AnimationController _locationPulseController;
  int driverResponseSeconds = 25;

  bool isDirectionDetailsInfoRequested = false;

  Future<void> requestRideForType(String carTypeUserRequested) async {
    if (!canRequestRide()) {
      return;
    }

    setState(() {
      appState = "requesting";
    });

    final requestSaved = await showWaitingContainer(
      helperFunctions.fareAmountCalculation(
        directionDetailsForTrip!,
        carTypeUserRequested,
      ),
    );
    if (!requestSaved) {
      return;
    }

    nearestOnlineDriversList = DriverFunctions.nearestOnlineDriversList;
    findDriverBasedOnCarType(carTypeUserRequested);
  }

  Widget buildRideTypeOption({
    required String carType,
    required IconData icon,
    required String subtitleKey,
    required VoidCallback onTap,
  }) {
    final fare = directionDetailsForTrip != null
        ? "\$ ${helperFunctions.fareAmountCalculation(directionDetailsForTrip!, carType)}"
        : context.tr('fetching');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 148,
        margin: const EdgeInsets.symmetric(horizontal: 7),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              SaberPalette.goldAccent.withValues(alpha: 0.18),
              SaberPalette.cardGrey,
              Colors.black.withValues(alpha: 0.82),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: SaberPalette.goldAccent.withValues(alpha: 0.34),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    SaberPalette.goldAccent,
                    SaberPalette.goldAccent.withValues(alpha: 0.48),
                    Colors.black.withValues(alpha: 0.18),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: SaberPalette.goldAccent.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.black, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              carType,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SaberPalette.goldAccent,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(subtitleKey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: SaberPalette.whiteText.withValues(alpha: 0.68),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              fare,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SaberPalette.whiteText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> loadCustomNearestDriverLocationIcon() async {
    carIconForNearestDriver = await _bitmapDescriptorFromIcon(
      icon: Icons.local_taxi_rounded,
      backgroundColor: SaberPalette.goldAccent,
      iconColor: Colors.black,
    );
    if (mounted) setState(() {});
  }

  Future<void> loadCustomUserLocationIcon() async {
    final userIcon = await _bitmapDescriptorFromIcon(
      icon: Icons.location_on_rounded,
      backgroundColor: SaberPalette.goldAccent,
      iconColor: Colors.black,
    );
    final pickupIcon = await _bitmapDescriptorFromIcon(
      icon: Icons.person_pin_circle_rounded,
      backgroundColor: SaberPalette.cardGrey,
      iconColor: SaberPalette.goldAccent,
      borderColor: SaberPalette.goldAccent,
    );
    final destinationIcon = await _bitmapDescriptorFromIcon(
      icon: Icons.flag_rounded,
      backgroundColor: SaberPalette.blackBackground,
      iconColor: SaberPalette.goldAccent,
      borderColor: SaberPalette.goldAccent,
    );
    customUserLocationIcon = userIcon;
    pickupLocationIcon = pickupIcon;
    destinationLocationIcon = destinationIcon;
    if (mounted) setState(() {});
  }

  void updateUserMarkerOnMap() {
    if (userLivePosition == null) {
      return;
    }

    final LatLng userLatLng = LatLng(
      userLivePosition!.latitude,
      userLivePosition!.longitude,
    );
    final pulseProgress = _locationPulseController.value;
    final pulseRadius = 110 + (pulseProgress * 90);
    final pulseAlpha = 0.18 * (1 - pulseProgress);

    markerSet.removeWhere((m) => m.markerId.value == "userLocation");
    markerSet.add(
      Marker(
        markerId: const MarkerId("userLocation"),
        position: userLatLng,
        icon:
            customUserLocationIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        zIndexInt: 10,
        infoWindow: InfoWindow(title: context.tr('my_live_location')),
      ),
    );

    cSet.removeWhere(
      (circle) =>
          circle.circleId.value == "userPulseCircle" ||
          circle.circleId.value == "nearbyDriversCircle",
    );
    cSet.addAll({
      Circle(
        circleId: const CircleId("nearbyDriversCircle"),
        center: userLatLng,
        radius: 15000,
        strokeColor: SaberPalette.goldAccent.withValues(alpha: 0.22),
        strokeWidth: 1,
        fillColor: SaberPalette.goldAccent.withValues(alpha: 0.035),
      ),
      Circle(
        circleId: const CircleId("userPulseCircle"),
        center: userLatLng,
        radius: pulseRadius,
        strokeColor: SaberPalette.goldAccent.withValues(alpha: pulseAlpha),
        strokeWidth: 2,
        fillColor: SaberPalette.goldAccent.withValues(alpha: pulseAlpha * 0.3),
      ),
    });

    setState(() {});
  }

  double get activeBottomPanelHeight {
    var height = userLocationContainerHeight;
    if (carTypeContainerHeight > height) height = carTypeContainerHeight;
    if (waitingForRideContainerHeight > height) {
      height = waitingForRideContainerHeight;
    }
    if (tripAcceptedDetailsContainerHeight > height) {
      height = tripAcceptedDetailsContainerHeight;
    }
    return height;
  }

  String currentLocationFallbackLabel() {
    return context.tr('my_live_location').replaceAll(':', '').trim();
  }

  String pickupDisplayText(ManageInfo manageInfo) {
    final pickUp = manageInfo.pickUp;
    final address =
        pickUp?.userAddressInReadableFormat?.trim().isNotEmpty == true
        ? pickUp!.userAddressInReadableFormat!.trim()
        : pickUp?.placeName?.trim();

    return address?.isNotEmpty == true ? address! : context.tr('fetching');
  }

  Future<void> updatePickupFromPosition(Position position) async {
    final fallbackAddress = Address(
      userAddressInReadableFormat: currentLocationFallbackLabel(),
      placeName: currentLocationFallbackLabel(),
      latPosition: position.latitude,
      lngPosition: position.longitude,
    );

    Provider.of<ManageInfo>(
      context,
      listen: false,
    ).updatePickUpAddress(fallbackAddress);

    await GMapFunctions.getHumanReadableAddressFromGeoGraphicCoOrdinates(
      position,
      context,
    );
  }

  Future<void> centerMapOnUser() async {
    var position = userLivePosition;
    if (position == null) {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        displaySnackBar(context.tr('location_disabled'), context);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        displaySnackBar(context.tr('location_permission_denied'), context);
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        displaySnackBar(context.tr('location_permission_forever'), context);
        await Geolocator.openAppSettings();
        return;
      }

      position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      userLivePosition = position;
      await updatePickupFromPosition(position);
      updateUserMarkerOnMap();
    } else if (Provider.of<ManageInfo>(context, listen: false).pickUp == null) {
      await updatePickupFromPosition(position);
    }

    await controllerGMapInstance?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 16,
        ),
      ),
    );
  }

  Future<void> obtainUserLivePosition() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint("â‌Œ Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      debugPrint("â‌Œ Permission denied again.");
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint(
        "ًںڑ« Permission permanently denied. Ask user to enable it from Settings.",
      );
      await Geolocator.openAppSettings();
      return;
    }

    final Position userCurrentPosition = await Geolocator.getCurrentPosition();
    userLivePosition = userCurrentPosition;

    final LatLng latLngUserPosition = LatLng(
      userLivePosition!.latitude,
      userLivePosition!.longitude,
    );

    final CameraPosition cp = CameraPosition(
      target: latLngUserPosition,
      zoom: 16,
    );

    controllerGMapInstance!.animateCamera(CameraUpdate.newCameraPosition(cp));

    await updatePickupFromPosition(userLivePosition!);
    updateUserMarkerOnMap();

    startGeoFireListener();
  }

  void carTypeDetailsContainer() {
    setState(() {
      userLocationContainerHeight = 0;
      carTypeContainerHeight = 340;
      drawerOpened = false;
    });

    fetchTripDirectionDetailsFromPickUpToDestination();
  }

  Future<void> fetchTripDirectionDetailsFromPickUpToDestination() async {
    final pickUp = Provider.of<ManageInfo>(context, listen: false).pickUp;
    final dropOffDestination = Provider.of<ManageInfo>(
      context,
      listen: false,
    ).destinationDropOff;

    if (pickUp?.latPosition == null ||
        pickUp?.lngPosition == null ||
        dropOffDestination?.latPosition == null ||
        dropOffDestination?.lngPosition == null) {
      displaySnackBar(context.tr('location_disabled'), context);
      clearGoogleMap();
      return;
    }

    final pickupLatLng = LatLng(pickUp!.latPosition!, pickUp.lngPosition!);
    final dropOffDestinationLatLng = LatLng(
      dropOffDestination!.latPosition!,
      dropOffDestination.lngPosition!,
    );

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    final directionDetailsFromAPI =
        await GMapFunctions.fetchDirectionDetailsFromAPI(
          pickupLatLng,
          dropOffDestinationLatLng,
        );

    Navigator.pop(context);

    if (directionDetailsFromAPI == null) {
      displaySnackBar(context.tr('api_error'), context);
      clearGoogleMap();
      return;
    }

    setState(() {
      directionDetailsForTrip = directionDetailsFromAPI;
    });

    final List<PointLatLng> latLngPolylinePoints =
        PolylinePoints.decodePolyline(
          directionDetailsForTrip!.encodedPointsForDrawingRoutes!,
        );

    polylineLatLng.clear();
    if (latLngPolylinePoints.isNotEmpty) {
      for (var point in latLngPolylinePoints) {
        polylineLatLng.add(LatLng(point.latitude, point.longitude));
      }
    }

    debugPrint("polylineLatLng = $polylineLatLng");

    pSet.clear();
    setState(() {
      final Polyline pLine = Polyline(
        polylineId: const PolylineId("pID"),
        color: Colors.white,
        points: polylineLatLng,
        jointType: JointType.round,
        width: 3,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        geodesic: true,
      );

      pSet.add(pLine);
    });

    //it will make sure that polyline is fit to the map
    LatLngBounds boundsLatLng;
    if (pickupLatLng.latitude > dropOffDestinationLatLng.latitude &&
        pickupLatLng.longitude > dropOffDestinationLatLng.longitude) {
      boundsLatLng = LatLngBounds(
        southwest: dropOffDestinationLatLng,
        northeast: pickupLatLng,
      );
    } else if (pickupLatLng.longitude > dropOffDestinationLatLng.longitude) {
      boundsLatLng = LatLngBounds(
        southwest: LatLng(
          pickupLatLng.latitude,
          dropOffDestinationLatLng.longitude,
        ),
        northeast: LatLng(
          dropOffDestinationLatLng.latitude,
          pickupLatLng.longitude,
        ),
      );
    } else if (pickupLatLng.latitude > dropOffDestinationLatLng.latitude) {
      boundsLatLng = LatLngBounds(
        southwest: LatLng(
          dropOffDestinationLatLng.latitude,
          pickupLatLng.longitude,
        ),
        northeast: LatLng(
          pickupLatLng.latitude,
          dropOffDestinationLatLng.longitude,
        ),
      );
    } else {
      boundsLatLng = LatLngBounds(
        southwest: pickupLatLng,
        northeast: dropOffDestinationLatLng,
      );
    }

    controllerGMapInstance!.animateCamera(
      CameraUpdate.newLatLngBounds(boundsLatLng, 72),
    );

    final Marker markerPickUpPoint = Marker(
      markerId: const MarkerId("ppMarkerID"),
      position: pickupLatLng,
      icon:
          pickupLocationIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(
        title: pickUp.placeName,
        snippet: context.tr('pickup_point'),
      ),
    );

    final Marker markerDropOffDestinationPoint = Marker(
      markerId: const MarkerId("dpMarkerID"),
      position: dropOffDestinationLatLng,
      icon:
          destinationLocationIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
      infoWindow: InfoWindow(
        title: dropOffDestination.placeName,
        snippet: context.tr('destination_point'),
      ),
    );

    setState(() {
      markerSet.add(markerPickUpPoint);
      markerSet.add(markerDropOffDestinationPoint);
    });

    final Circle circlePP = Circle(
      circleId: const CircleId('pCircleID'),
      strokeColor: Colors.blue,
      strokeWidth: 2,
      radius: 6,
      center: pickupLatLng,
      fillColor: Colors.white,
    );

    final Circle circleDP = Circle(
      circleId: const CircleId('dCircleID'),
      strokeColor: Colors.blue,
      strokeWidth: 2,
      radius: 6,
      center: dropOffDestinationLatLng,
      fillColor: Colors.white,
    );

    setState(() {
      cSet.add(circlePP);
      cSet.add(circleDP);
    });
  }

  void startGeoFireListener() {
    Geofire.initialize("liveDrivers");

    geoFireSubscription =
        Geofire.queryAtLocation(
          userLivePosition!.latitude,
          userLivePosition!.longitude,
          15,
        )!.listen((driver) {
          if (driver != null) {
            final liveDriverInfo = driver["callBack"];

            switch (liveDriverInfo) {
              //within radius 15 around user Location when any driver is online or become online
              case Geofire.onKeyEntered:
                final NearestOnlineDrivers onlineDriver =
                    NearestOnlineDrivers();
                onlineDriver.driverKey = driver["key"];
                onlineDriver.driverLatitude = driver["latitude"];
                onlineDriver.driverLongitude = driver["longitude"];
                DriverFunctions.nearestOnlineDriversList.add(onlineDriver);
                if (onlineNearestDriversKeysLoaded == true) {
                  updateNearestOnlineDriverMarkerOnGoogleMap();
                }
                break;

              //when any driver go outside from radius 15 around user Location / when any driver become offline
              case Geofire.onKeyExited:
                DriverFunctions.deleteDriverFromList(driver["key"]);
                updateNearestOnlineDriverMarkerOnGoogleMap();
                break;

              //when any driver is moving around user location within radius 15
              case Geofire.onKeyMoved:
                final NearestOnlineDrivers onlineDriver =
                    NearestOnlineDrivers();
                onlineDriver.driverKey = driver["key"];
                onlineDriver.driverLatitude = driver["latitude"];
                onlineDriver.driverLongitude = driver["longitude"];
                DriverFunctions.updateNearestOnlineDriversLocation(
                  onlineDriver,
                );
                updateNearestOnlineDriverMarkerOnGoogleMap();
                break;

              case Geofire.onGeoQueryReady:
                onlineNearestDriversKeysLoaded = true;
                updateNearestOnlineDriverMarkerOnGoogleMap();
                break;
            }

            updateUserMarkerOnMap();
          }
        });
  }

  void updateNearestOnlineDriverMarkerOnGoogleMap() {
    final Set<Marker> tempMarkerSet = <Marker>{};
    for (NearestOnlineDrivers nearestOnlineDriver
        in DriverFunctions.nearestOnlineDriversList) {
      final LatLng driverCurrentPosition = LatLng(
        nearestOnlineDriver.driverLatitude!,
        nearestOnlineDriver.driverLongitude!,
      );

      final Marker driverMarker = Marker(
        markerId: MarkerId("driverKey = ${nearestOnlineDriver.driverKey}"),
        position: driverCurrentPosition,
        icon:
            carIconForNearestDriver ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        zIndexInt: 5,
      );

      tempMarkerSet.add(driverMarker);
    }

    if (userLivePosition != null) {
      tempMarkerSet.add(
        Marker(
          markerId: const MarkerId("userLocation"),
          position: LatLng(
            userLivePosition!.latitude,
            userLivePosition!.longitude,
          ),
          icon:
              customUserLocationIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
          zIndexInt: 10,
          infoWindow: InfoWindow(title: context.tr('my_live_location')),
        ),
      );
    }

    setState(() {
      markerSet = tempMarkerSet;
    });
  }

  Future<bool> showWaitingContainer(fareAmount) async {
    setState(() {
      carTypeContainerHeight = 0;
      waitingForRideContainerHeight = 210;
      drawerOpened = true;
    });

    try {
      await storeRideRequestDataToDatabase(fareAmount);
      return true;
    } catch (error) {
      debugPrint('REGA RIDER: failed to save ride request: $error');
      displaySnackBar(context.tr('api_error'), context);
      deleteRideRequest();
      clearGoogleMap();
      return false;
    }
  }

  bool canRequestRide() {
    if (directionDetailsForTrip == null) {
      displaySnackBar(context.tr('api_error'), context);
      return false;
    }

    return true;
  }

  Future<void> getUpdatedTripInfoFromDriverCurrentPositionToUserPickup(
    driverCurrentPositionLatLng,
  ) async {
    if (!isDirectionDetailsInfoRequested) {
      isDirectionDetailsInfoRequested = true;

      final userPickUpPositionLatLng = LatLng(
        userLivePosition!.latitude,
        userLivePosition!.longitude,
      );

      final directionDetailsInfoForPickup =
          await GMapFunctions.fetchDirectionDetailsFromAPI(
            driverCurrentPositionLatLng,
            userPickUpPositionLatLng,
          );

      if (directionDetailsInfoForPickup == null) {
        return;
      }

      setState(() {
        displayTripStatus = context.tr(
          'driver_arrive_in',
          args: {'duration': directionDetailsInfoForPickup.duration ?? ''},
        );
      });

      isDirectionDetailsInfoRequested = false;
    }
  }

  Future<void> getUpdatedTripInfoFromDriverCurrentPositionToUserDestination(
    driverCurrentPositionLatLng,
  ) async {
    if (!isDirectionDetailsInfoRequested) {
      isDirectionDetailsInfoRequested = true;

      final dropOffPosition = Provider.of<ManageInfo>(
        context,
        listen: false,
      ).destinationDropOff;
      final userDropOfPositionLatLng = LatLng(
        dropOffPosition!.latPosition!,
        dropOffPosition.lngPosition!,
      );

      final directionDetailsInfoForDropOff =
          await GMapFunctions.fetchDirectionDetailsFromAPI(
            driverCurrentPositionLatLng,
            userDropOfPositionLatLng,
          );

      if (directionDetailsInfoForDropOff == null) {
        return;
      }

      setState(() {
        displayTripStatus = context.tr(
          'dropping_off_in',
          args: {'duration': directionDetailsInfoForDropOff.duration ?? ''},
        );
      });

      isDirectionDetailsInfoRequested = false;
    }
  }

  Future<void> storeRideRequestDataToDatabase(fareAmount) async {
    rideRequestReference = FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .push();
    final String? rideRequestID = rideRequestReference!.key;

    final pickUp = Provider.of<ManageInfo>(context, listen: false).pickUp;
    final dropOffDestination = Provider.of<ManageInfo>(
      context,
      listen: false,
    ).destinationDropOff;

    final Map userPickUpLatLng = {
      "latitude": pickUp!.latPosition.toString(),
      "longitude": pickUp.lngPosition.toString(),
    };

    final Map userDropOffLatLng = {
      "latitude": dropOffDestination!.latPosition.toString(),
      "longitude": dropOffDestination.lngPosition.toString(),
    };

    final Map driverLatLng = {"latitude": "", "longitude": ""};

    final Map rideRequestInfoMap = {
      "tripID": rideRequestID,
      "publishDateTime": DateTime.now().toString(),

      "userName": nameOfUser,
      "userPhone": phoneOfUser,
      "userID": FirebaseAuth.instance.currentUser!.uid,

      "pickUpLatLng": userPickUpLatLng,
      "dropOffLatLng": userDropOffLatLng,

      "pickUpAddress": pickUp.placeName,
      "dropOffAddress": dropOffDestination.placeName,

      "driverID": "waiting",
      "carDetails": "",
      "driverLocation": driverLatLng,
      "driverName": "",
      "driverPhone": "",

      "fareAmount": fareAmount,
      "status": "new",
    };
    await rideRequestReference!.set(rideRequestInfoMap);

    rideStatusListener = rideRequestReference!.onValue.listen((
      eventDataSnap,
    ) async {
      if (eventDataSnap.snapshot.value == null) {
        return;
      }

      final ride = RideRequestModel.fromSnapshotValue(
        eventDataSnap.snapshot.value,
        id: rideRequestID ?? '',
      );

      if (ride.carDetails.isNotEmpty) {
        driverCarDetails = ride.carDetails;
      }

      status = ride.status;

      if (ride.driverName.isNotEmpty) {
        driverName = ride.driverName;
      }

      if (ride.driverPhone.isNotEmpty) {
        driverPhoneNumber = ride.driverPhone;
      }

      final driverCurrentPositionLatLng = ride.driverLocation;
      if (driverCurrentPositionLatLng != null) {
        if (status == "accepted") {
          getUpdatedTripInfoFromDriverCurrentPositionToUserPickup(
            driverCurrentPositionLatLng,
          );
        } else if (status == "arrived") {
          setState(() {
            displayTripStatus = context.tr('driver_arrived');
          });
        } else if (status == "ontrip") {
          getUpdatedTripInfoFromDriverCurrentPositionToUserDestination(
            driverCurrentPositionLatLng,
          );
        }
      }

      if (status == "accepted") {
        showRideDetailsContainer();

        Geofire.stopListener();

        setState(() {
          markerSet.removeWhere(
            (element) => element.markerId.value.contains("driverKey"),
          );
        });
      }

      if (status == "ended") {
        if (ride.fareAmount.isNotEmpty) {
          final paymentDialogRes = await showDialog(
            context: context,
            builder: (BuildContext context) => TripPaymentDialog(
              totalFareAmount: ride.fareAmount,
              carTypeChecker: driverCarTypeRetrieved,
              rideId: ride.tripId,
            ),
          );

          if (paymentDialogRes == "paid") {
            rideRequestReference!.onDisconnect();
            rideRequestReference = null;

            rideStatusListener!.cancel();
            rideStatusListener = null;

            clearGoogleMap();
            if (userLivePosition != null) {
              startGeoFireListener();
            }
          }
        }
      }
    });
  }

  void showRideDetailsContainer() {
    setState(() {
      carTypeContainerHeight = 0;
      waitingForRideContainerHeight = 0;
      tripAcceptedDetailsContainerHeight = 201;
    });
  }

  void clearGoogleMap() {
    setState(() {
      polylineLatLng.clear();
      pSet.clear();
      markerSet.clear();
      cSet.clear();
      userLocationContainerHeight = 200;
      carTypeContainerHeight = 0;
      waitingForRideContainerHeight = 0;
      tripAcceptedDetailsContainerHeight = 0;
      drawerOpened = true;

      driverName = "";
      driverPhoneNumber = "";
      driverCarDetails = "";

      status = "";
      displayTripStatus = context.tr('driver_arrive_soon');
    });
  }

  void deleteRideRequest() {
    rideRequestReference?.remove();

    timeoutTimer?.cancel();
    rideStatusListener?.cancel();
    driverResponseSubscription?.cancel();
    geoFireSubscription?.cancel();
    driverResponseSubscription = null;

    setState(() {
      appState = "normal";
    });
  }

  void resetRideSearchWithoutRestart(String messageKey) {
    deleteRideRequest();
    clearGoogleMap();
    displaySnackBar(context.tr(messageKey), context);
    if (userLivePosition != null) {
      startGeoFireListener();
    }
  }

  @override
  void dispose() {
    timeoutTimer?.cancel();
    rideStatusListener?.cancel();
    driverResponseSubscription?.cancel();
    geoFireSubscription?.cancel();
    controllerGMapInstance?.dispose();
    _locationPulseController.dispose();
    super.dispose();
  }

  Future<void> findDriverBasedOnCarType(String carTypeUserRequested) async {
    if (nearestOnlineDriversList == null || nearestOnlineDriversList!.isEmpty) {
      resetRideSearchWithoutRestart('no_driver_found');
      return;
    }

    try {
      while (nearestOnlineDriversList!.isNotEmpty) {
        final pickADriverFromList = nearestOnlineDriversList![0];
        String driverCarTypeRetrieved = "";

        final DatabaseReference reference = FirebaseDatabase.instance
            .ref()
            .child("allDrivers")
            .child(pickADriverFromList.driverKey.toString());

        final DataSnapshot snapshot = await reference.get();
        final driver = DriverModel.fromSnapshotValue(
          snapshot.value,
          id: pickADriverFromList.driverKey.toString(),
        );
        driverCarTypeRetrieved = driver.carType;

        if (driverCarTypeRetrieved == carTypeUserRequested) {
          await sendPushNotificationToDriver(
            pickADriverFromList,
            carTypeUserRequested,
          );
          return;
        } else {
          nearestOnlineDriversList!.removeAt(0);
        }
      }
    } catch (error) {
      debugPrint('REGA RIDER: failed while finding driver: $error');
      resetRideSearchWithoutRestart('api_error');
      return;
    }

    resetRideSearchWithoutRestart('no_driver_found');
  }

  Future<void> sendPushNotificationToDriver(
    NearestOnlineDrivers driverPicked,
    String carTypeUserRequested,
  ) async {
    final DatabaseReference pickedDriverRef = FirebaseDatabase.instance
        .ref()
        .child("allDrivers")
        .child(driverPicked.driverKey.toString())
        .child("newRideStatus");

    try {
      await FirebaseFunctions.instanceFor(
        region: 'europe-west1',
      ).httpsCallable('dispatchNearestDriver').call({
        'rideId': rideRequestReference!.key,
        'driverId': driverPicked.driverKey.toString(),
      });

      final DatabaseReference fcmTokenRef = FirebaseDatabase.instance
          .ref()
          .child("allDrivers")
          .child(driverPicked.driverKey.toString())
          .child("fcmToken");

      final infoSnapshot = await fcmTokenRef.once();
      if (infoSnapshot.snapshot.value != null) {
        final String fcmDeviceRecognitionToken = infoSnapshot.snapshot.value
            .toString();

        if (!mounted) {
          return;
        }
        PushNotificationSystem.sendNotificationToChosenDriver(
          fcmDeviceRecognitionToken,
          context,
          rideRequestReference!.key.toString(),
          driverId: driverPicked.driverKey.toString(),
        );
      }

      await driverResponseSubscription?.cancel();
      driverRequestTimeout = 25;
      if (mounted) {
        setState(() => driverResponseSeconds = driverRequestTimeout);
      }
      driverResponseSubscription = pickedDriverRef.onValue.listen((snap) {
        if (snap.snapshot.value.toString() == "accepted") {
          timeoutTimer?.cancel();
          driverRequestTimeout = 25;
          if (mounted) {
            setState(() => driverResponseSeconds = driverRequestTimeout);
          }
          driverResponseSubscription?.cancel();
          driverResponseSubscription = null;
        }
      });

      // Start timeout countdown
      timeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        driverRequestTimeout -= 1;
        if (mounted) {
          setState(() => driverResponseSeconds = driverRequestTimeout);
        }

        if (appState != "requesting") {
          timer.cancel();
          driverResponseSubscription?.cancel();
          driverResponseSubscription = null;
          pickedDriverRef.set("cancelled");
          driverRequestTimeout = 25;
          if (mounted) {
            setState(() => driverResponseSeconds = driverRequestTimeout);
          }
        }

        if (driverRequestTimeout == 0) {
          timer.cancel();
          driverResponseSubscription?.cancel();
          driverResponseSubscription = null;
          pickedDriverRef.set("timeout");
          driverRequestTimeout = 25;
          if (mounted) {
            setState(() => driverResponseSeconds = driverRequestTimeout);
          }

          // Remove picked driver from list and find next driver
          nearestOnlineDriversList!.remove(driverPicked);

          if (nearestOnlineDriversList!.isEmpty) {
            resetRideSearchWithoutRestart('no_driver_found');
            return;
          }

          findDriverBasedOnCarType(carTypeUserRequested);
        }
      });
    } catch (error) {
      debugPrint('REGA RIDER: failed to notify driver: $error');
      nearestOnlineDriversList?.remove(driverPicked);
      if (nearestOnlineDriversList == null ||
          nearestOnlineDriversList!.isEmpty) {
        resetRideSearchWithoutRestart('api_error');
        return;
      }
      await findDriverBasedOnCarType(carTypeUserRequested);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _locationPulseController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1800),
          )
          ..addListener(() {
            if (mounted && userLivePosition != null) {
              updateUserMarkerOnMap();
            }
          })
          ..repeat();

    debugPrint("REGA RIDER HOME: initState called");
    PushNotificationSystem().saveFCMToken();
    loadCustomUserLocationIcon();
    loadCustomNearestDriverLocationIcon();
    helperFunctions.retrieveUserData(context);
  }

  @override
  Widget build(BuildContext context) {
    final manageInfo = context.watch<ManageInfo>();

    return Scaffold(
      key: scaffoldStateKey,
      drawer: const UserDrawer(),
      body: Stack(
        children: [
          GoogleMap(
            padding: EdgeInsets.only(top: 27, bottom: paddingFromBottomGMap),
            mapType: MapType.normal,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            markers: markerSet,
            polylines: pSet,
            circles: cSet,
            initialCameraPosition: defaultLocation,
            style: mapStyleCustom,
            onMapCreated: (GoogleMapController mapControllerGoogle) {
              controllerGMapInstance = mapControllerGoogle;
              controllerGMapCompleter.complete(controllerGMapInstance);

              setState(() {
                paddingFromBottomGMap = 302;
              });

              obtainUserLivePosition();
            },
          ),

          PositionedDirectional(
            end: 22,
            bottom: activeBottomPanelHeight + 22,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: centerMapOnUser,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: SaberPalette.cardGrey.withValues(alpha: 0.94),
                      shape: BoxShape.circle,
                      border: Border.all(color: SaberPalette.goldAccent),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.38),
                          blurRadius: 14,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: SaberPalette.goldAccent,
                      size: 23,
                    ),
                  ),
                ),
              ),
            ),
          ),

          PositionedDirectional(
            top: 0,
            start: 21,
            end: 24,
            child: SafeArea(
              minimum: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (drawerOpened == true) {
                        scaffoldStateKey.currentState!.openDrawer();
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(21),
                        boxShadow: const [
                          BoxShadow(
                            color: SaberPalette.goldAccent,
                            blurRadius: 6,
                            spreadRadius: 0.6,
                            offset: Offset(0.72, 0.72),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        backgroundColor: SaberPalette.cardGrey,
                        radius: 21,
                        child: Icon(
                          color: SaberPalette.whiteText,
                          drawerOpened == true ? Icons.settings : Icons.close,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _RiderTopGlassBar(
                      label: context.tr('rega_ride_now'),
                      value: pickupDisplayText(manageInfo),
                    ),
                  ),
                ],
              ),
            ),
          ),

          ///USER LOCATION CONTAINER
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: userLocationContainerHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    SaberPalette.cardGrey.withValues(alpha: 0.96),
                    Colors.black.withValues(alpha: 0.98),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(19),
                  topLeft: Radius.circular(19),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    const _LuxuryGrabber(),

                    const SizedBox(height: 17.0),

                    Row(
                      children: [
                        const Icon(
                          Icons.my_location,
                          color: SaberPalette.goldAccent,
                          size: 20,
                        ),

                        const SizedBox(width: 12.0),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('my_live_location'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: SaberPalette.whiteText,
                                ),
                              ),
                              Text(
                                pickupDisplayText(manageInfo),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: SaberPalette.whiteText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 17.0),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SaberPalette.goldAccent,
                    ),

                    const SizedBox(height: 17.0),

                    ElevatedButton(
                      onPressed: () async {
                        final dropOffLocResponse = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => const SearchDropOffLocationScreen(),
                          ),
                        );

                        if (dropOffLocResponse == "destinationSelected") {
                          carTypeDetailsContainer();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SaberPalette.goldAccent,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(
                          color: SaberPalette.goldAccent,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        context.tr('request_luxury_ride'),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          ///SELECT CAR TYPE CONTAINER
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: carTypeContainerHeight,
              decoration: BoxDecoration(
                color: SaberPalette.cardGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: SaberPalette.blackBackground.withValues(alpha: 0.34),
                    blurRadius: 14.0,
                    spreadRadius: 0.4,
                    offset: const Offset(.8, .8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(child: _LuxuryGrabber()),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('choose_car'),
                      style: const TextStyle(
                        color: SaberPalette.whiteText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          buildRideTypeOption(
                            carType: "CarX",
                            icon: Icons.local_taxi,
                            subtitleKey: 'carx_subtitle',
                            onTap: () => requestRideForType("CarX"),
                          ),
                          buildRideTypeOption(
                            carType: "CarXL",
                            icon: Icons.airport_shuttle,
                            subtitleKey: 'carxl_subtitle',
                            onTap: () => requestRideForType("CarXL"),
                          ),
                          buildRideTypeOption(
                            carType: "CarSUV",
                            icon: Icons.directions_car_filled,
                            subtitleKey: 'carsuv_subtitle',
                            onTap: () => requestRideForType("CarSUV"),
                          ),
                          buildRideTypeOption(
                            carType: "SportsCar",
                            icon: Icons.electric_car,
                            subtitleKey: 'sportscar_subtitle',
                            onTap: () => requestRideForType("SportsCar"),
                          ),
                        ],
                      ),
                    ),

                    const Divider(thickness: 1, color: SaberPalette.goldAccent),

                    Text(
                      (directionDetailsForTrip != null)
                          ? context.tr(
                              'distance',
                              args: {
                                'value':
                                    directionDetailsForTrip!.distance ?? '',
                              },
                            )
                          : context.tr('fetching'),
                      style: const TextStyle(
                        fontSize: 15,
                        color: SaberPalette.whiteText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(thickness: 1, color: SaberPalette.goldAccent),

                    Text(
                      (directionDetailsForTrip != null)
                          ? context.tr(
                              'duration',
                              args: {
                                'value':
                                    directionDetailsForTrip!.duration ?? '',
                              },
                            )
                          : context.tr('fetching'),
                      style: const TextStyle(
                        fontSize: 15,
                        color: SaberPalette.whiteText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(thickness: 1, color: SaberPalette.goldAccent),
                  ],
                ),
              ),
            ),
          ),

          ///WAITING FOR RIDE - ANIMATION - CONTAINER
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: waitingForRideContainerHeight,
              decoration: BoxDecoration(
                color: SaberPalette.cardGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: SaberPalette.blackBackground.withValues(alpha: 0.42),
                    blurRadius: 16.0,
                    spreadRadius: 0.6,
                    offset: const Offset(0.65, 0.65),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),

                    SizedBox(
                      width: 202,
                      child: LoadingAnimationWidget.staggeredDotsWave(
                        color: SaberPalette.goldAccent,
                        size: 49,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      context.tr('searching_driver'),
                      style: const TextStyle(color: SaberPalette.whiteText),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: SaberPalette.goldAccent.withValues(
                            alpha: 0.38,
                          ),
                        ),
                      ),
                      child: Text(
                        '${driverResponseSeconds}s',
                        style: const TextStyle(
                          color: SaberPalette.goldAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: () {
                        clearGoogleMap();
                        deleteRideRequest();
                        if (userLivePosition != null) {
                          startGeoFireListener();
                        }
                      },
                      child: Container(
                        height: 49,
                        width: 49,
                        decoration: BoxDecoration(
                          color: SaberPalette.goldAccent,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            width: 1.5,
                            color: SaberPalette.goldAccent,
                          ),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: SaberPalette.cardGrey,
                          size: 25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          ///TRIP DETAILS INFO CONTAINER
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: tripAcceptedDetailsContainerHeight,
              decoration: BoxDecoration(
                color: SaberPalette.cardGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: SaberPalette.blackBackground.withValues(alpha: 0.42),
                    blurRadius: 13.0,
                    spreadRadius: 0.6,
                    offset: const Offset(0.66, 0.66),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          displayTripStatus,
                          style: const TextStyle(
                            fontSize: 16,
                            color: SaberPalette.whiteText,
                            fontFamily: "MontserratBold",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 19),

                    const Divider(
                      height: 1,
                      color: SaberPalette.goldAccent,
                      thickness: 1,
                    ),

                    const SizedBox(height: 19),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            helperFunctions.dialPhoneNumber(driverPhoneNumber);
                          },
                          child: const Icon(
                            Icons.phone_iphone,
                            color: SaberPalette.whiteText,
                            size: 44,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driverName,
                              style: const TextStyle(
                                fontSize: 20,
                                color: SaberPalette.whiteText,
                              ),
                            ),

                            Text(
                              driverCarDetails,
                              style: const TextStyle(
                                fontSize: 14,
                                color: SaberPalette.whiteText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 19),

                    const Divider(
                      height: 1,
                      color: SaberPalette.goldAccent,
                      thickness: 1,
                    ),

                    const SizedBox(height: 19),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderTopGlassBar extends StatelessWidget {
  const _RiderTopGlassBar({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: SaberPalette.goldAccent.withValues(alpha: 0.32),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: SaberPalette.goldAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.route,
                  color: SaberPalette.goldAccent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: SaberPalette.whiteText.withValues(alpha: 0.62),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SaberPalette.whiteText,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LuxuryGrabber extends StatelessWidget {
  const _LuxuryGrabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        gradient: LinearGradient(
          colors: [
            SaberPalette.goldAccent.withValues(alpha: 0.18),
            SaberPalette.goldAccent,
            SaberPalette.goldAccent.withValues(alpha: 0.18),
          ],
        ),
      ),
    );
  }
}

Future<BitmapDescriptor> _bitmapDescriptorFromIcon({
  required IconData icon,
  required Color backgroundColor,
  required Color iconColor,
  Color? borderColor,
  double size = 96,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(size / 2, size / 2);
  final radius = size * 0.42;

  canvas.drawCircle(
    center.translate(0, size * 0.05),
    radius,
    Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
  canvas.drawCircle(center, radius, Paint()..color = backgroundColor);
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = borderColor ?? SaberPalette.goldAccent.withValues(alpha: 0.55),
  );

  final iconPainter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        color: iconColor,
        fontSize: size * 0.42,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  iconPainter.paint(
    canvas,
    Offset((size - iconPainter.width) / 2, (size - iconPainter.height) / 2),
  );

  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return BitmapDescriptor.bytes(
    Uint8List.view(bytes!.buffer),
    width: size / 2,
    height: size / 2,
  );
}
