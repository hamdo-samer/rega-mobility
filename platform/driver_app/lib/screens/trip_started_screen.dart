import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:driver_app/helper/gmap_functions.dart';
import 'package:driver_app/brand_colors.dart';
import 'package:driver_app/localization/app_localizations.dart';
import 'package:driver_app/models/RideRequestDetails.dart';
import 'package:driver_app/widgets/trip_payment_dialog.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../driver_info.dart';
import '../helper/helper_functions.dart';
import '../mapStyleCustom.dart';
import '../map_info.dart';
import '../widgets/loading_dialog.dart';

class TripStartedScreen extends StatefulWidget {
  final RideRequestDetails? tripInfo;

  const TripStartedScreen({super.key, this.tripInfo});

  @override
  State<TripStartedScreen> createState() => _TripStartedScreenState();
}

class _TripStartedScreenState extends State<TripStartedScreen> {
  final Completer<GoogleMapController> controllerGMapCompleter =
      Completer<GoogleMapController>();
  GoogleMapController? controllerGMapInstance;
  double paddingFromBottomGMap = 0;
  HelperFunctions helperFunctions = HelperFunctions();

  Set<Marker> markersSet = <Marker>{};
  List<LatLng> latLngPolylineList = [];
  Set<Circle> cSet = <Circle>{};
  Set<Polyline> pSet = <Polyline>{};

  BitmapDescriptor? driverCarMarkerIcon;
  BitmapDescriptor? pickupMarkerIcon;
  BitmapDescriptor? destinationMarkerIcon;

  bool directionDetailsRequested = false;
  Color btnColour = SaberPalette.goldAccent;
  String durationString = "";
  String distanceString = "";
  String buttonTitleKey = "arrived";
  String rideStatus = "accepted";

  Future<void> createMapMarkerIcons() async {
    if (driverCarMarkerIcon != null &&
        pickupMarkerIcon != null &&
        destinationMarkerIcon != null) {
      return;
    }

    final driverIcon = await _bitmapDescriptorFromIcon(
      icon: Icons.navigation_rounded,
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

    if (!mounted) return;
    setState(() {
      driverCarMarkerIcon = driverIcon;
      pickupMarkerIcon = pickupIcon;
      destinationMarkerIcon = destinationIcon;
    });
  }

  void startObtainingDriverLocationUpdates() {
    driverPositionStreamSubscriptionForTripStarted =
        Geolocator.getPositionStream().listen((Position driverCurrentPosition) {
          driverLivePosition = driverCurrentPosition;

          final LatLng currentPositionLatLngOfDriver = LatLng(
            driverCurrentPosition.latitude,
            driverCurrentPosition.longitude,
          );

          final Marker driverCarMarker = Marker(
            markerId: const MarkerId("driverCarMarkerID"),
            position: currentPositionLatLngOfDriver,
            icon:
                driverCarMarkerIcon ??
                BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueYellow,
                ),
            infoWindow: InfoWindow(title: context.tr('my_position')),
          );

          setState(() {
            final CameraPosition cp = CameraPosition(
              target: currentPositionLatLngOfDriver,
              zoom: 16,
            );
            controllerGMapInstance!.animateCamera(
              CameraUpdate.newCameraPosition(cp),
            );

            markersSet.removeWhere(
              (element) => element.markerId.value == "driverCarMarkerID",
            );
            markersSet.add(driverCarMarker);
          });

          //Ride Details Information - UPDATE
          getAndSetTripDetails();

          final Map driverLiveLocationLatLngMap = {
            "latitude": driverLivePosition!.latitude,
            "longitude": driverLivePosition!.longitude,
          };
          FirebaseDatabase.instance
              .ref()
              .child("rideRequests")
              .child(widget.tripInfo!.rideID!)
              .child("driverLocation")
              .set(driverLiveLocationLatLngMap);
        });
  }

  Future<void> storeDriverInfoToRideRequest() async {
    final Map<String, dynamic> driverInfoMap = {
      "carDetails": "$carColor - $carModel - $carNumber",
      "carType": carType,

      "status": "accepted",

      "driverID": FirebaseAuth.instance.currentUser!.uid,
      "driverName": nameOfDriver,
      "driverPhone": phoneOfDriver,
    };

    await FirebaseDatabase.instance
        .ref()
        .child("rideRequests")
        .child(widget.tripInfo!.rideID!)
        .update(driverInfoMap);
  }

  Future<void> getDirectionDetailsAndDrawPolyline(
    sourcePositionLatLng,
    destinationPositionLatLng,
  ) async {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    final directionDetailsInfo =
        await GMapFunctions.fetchDirectionDetailsFromAPI(
          sourcePositionLatLng,
          destinationPositionLatLng,
        );

    Navigator.pop(context);

    final List<PointLatLng> pointsLatLng = PolylinePoints.decodePolyline(
      directionDetailsInfo!.encodedPointsForDrawingRoutes!,
    );

    latLngPolylineList.clear();

    if (pointsLatLng.isNotEmpty) {
      for (var pointLatLng in pointsLatLng) {
        latLngPolylineList.add(
          LatLng(pointLatLng.latitude, pointLatLng.longitude),
        );
      }
    }

    pSet.clear();
    setState(() {
      final Polyline polyline = Polyline(
        polylineId: const PolylineId("routeID"),
        color: Colors.white,
        points: latLngPolylineList,
        jointType: JointType.round,
        width: 5,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        geodesic: true,
      );

      pSet.add(polyline);
    });

    LatLngBounds latLngBoundsIns;
    if (sourcePositionLatLng.latitude > destinationPositionLatLng.latitude &&
        sourcePositionLatLng.longitude > destinationPositionLatLng.longitude) {
      latLngBoundsIns = LatLngBounds(
        southwest: destinationPositionLatLng,
        northeast: sourcePositionLatLng,
      );
    } else if (sourcePositionLatLng.longitude >
        destinationPositionLatLng.longitude) {
      latLngBoundsIns = LatLngBounds(
        southwest: LatLng(
          sourcePositionLatLng.latitude,
          destinationPositionLatLng.longitude,
        ),
        northeast: LatLng(
          destinationPositionLatLng.latitude,
          sourcePositionLatLng.longitude,
        ),
      );
    } else if (sourcePositionLatLng.latitude >
        destinationPositionLatLng.latitude) {
      latLngBoundsIns = LatLngBounds(
        southwest: LatLng(
          destinationPositionLatLng.latitude,
          sourcePositionLatLng.longitude,
        ),
        northeast: LatLng(
          sourcePositionLatLng.latitude,
          destinationPositionLatLng.longitude,
        ),
      );
    } else {
      latLngBoundsIns = LatLngBounds(
        southwest: sourcePositionLatLng,
        northeast: destinationPositionLatLng,
      );
    }

    controllerGMapInstance!.animateCamera(
      CameraUpdate.newLatLngBounds(latLngBoundsIns, 72),
    );

    final Marker sourceMarker = Marker(
      markerId: const MarkerId('sourceID'),
      position: sourcePositionLatLng,
      icon:
          pickupMarkerIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    );

    final Marker destinationMarker = Marker(
      markerId: const MarkerId('destinationID'),
      position: destinationPositionLatLng,
      icon:
          destinationMarkerIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
    );

    setState(() {
      markersSet.add(sourceMarker);
      markersSet.add(destinationMarker);
    });

    final Circle sourceCircle = Circle(
      circleId: const CircleId('sourceCircleID'),
      strokeColor: Colors.blue,
      strokeWidth: 4,
      radius: 14,
      center: sourcePositionLatLng,
      fillColor: Colors.white,
    );

    final Circle destinationCircle = Circle(
      circleId: const CircleId('destinationCircleID'),
      strokeColor: Colors.blue,
      strokeWidth: 4,
      radius: 14,
      center: destinationPositionLatLng,
      fillColor: Colors.white,
    );

    setState(() {
      cSet.add(sourceCircle);
      cSet.add(destinationCircle);
    });
  }

  Future<void> getAndSetTripDetails() async {
    if (!directionDetailsRequested) {
      directionDetailsRequested = true;

      if (driverLivePosition == null) {
        return;
      }

      final driverCurrentPositionLatLng = LatLng(
        driverLivePosition!.latitude,
        driverLivePosition!.longitude,
      );

      LatLng destinationPositionLatLng;

      if (rideStatus == "accepted") {
        //for the pickup
        destinationPositionLatLng = widget.tripInfo!.pickUpLatLng!;
      } else {
        //for the destination
        destinationPositionLatLng = widget.tripInfo!.destinationLatLng!;
      }

      final directionDetails = await GMapFunctions.fetchDirectionDetailsFromAPI(
        driverCurrentPositionLatLng,
        destinationPositionLatLng,
      );

      if (directionDetails != null) {
        directionDetailsRequested = false;

        setState(() {
          durationString = directionDetails.duration!;
          distanceString = directionDetails.distance!;
        });
      }
    }
  }

  Future<void> tripEnd() async {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    try {
      final result = await FirebaseFunctions.instanceFor(region: 'europe-west1')
          .httpsCallable('completeRide')
          .call({'rideId': widget.tripInfo!.rideID, 'carType': carType});

      final data = result.data;
      final totalFareAmount = data is Map
          ? data['fareAmount']?.toString() ?? '0'
          : '0';

      driverPositionStreamSubscriptionForTripStarted!.cancel();
      if (!mounted) return;
      Navigator.pop(context);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) =>
            TripPaymentDialog(totalFareAmount: totalFareAmount.toString()),
      );
    } on FirebaseFunctionsException catch (error) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? context.tr('api_error'))),
      );
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    storeDriverInfoToRideRequest();
    createMapMarkerIcons();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();

    buttonTitleKey = "arrived";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            padding: EdgeInsets.only(top: 27, bottom: paddingFromBottomGMap),
            mapType: MapType.normal,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            polylines: pSet,
            circles: cSet,
            markers: markersSet,
            initialCameraPosition: defaultLocation,
            style: mapStyleCustom,
            onMapCreated: (GoogleMapController mapControllerGoogle) async {
              controllerGMapInstance = mapControllerGoogle;
              controllerGMapCompleter.complete(controllerGMapInstance);

              setState(() {
                paddingFromBottomGMap = 450;
              });

              final currentPositionLatLngOfDriver = LatLng(
                driverLivePosition!.latitude,
                driverLivePosition!.longitude,
              );

              final pickUpPositionLatLngOfUser = widget.tripInfo!.pickUpLatLng;

              await getDirectionDetailsAndDrawPolyline(
                currentPositionLatLngOfDriver,
                pickUpPositionLatLngOfUser,
              );

              startObtainingDriverLocationUpdates();
            },
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 401,
              decoration: BoxDecoration(
                color: SaberPalette.cardGrey,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(17),
                  topLeft: Radius.circular(17),
                ),
                boxShadow: [
                  BoxShadow(
                    color: SaberPalette.blackBackground.withValues(alpha: 0.42),
                    blurRadius: 13,
                    spreadRadius: 0.55,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        context.tr('duration', args: {'value': durationString}),
                        style: const TextStyle(
                          color: SaberPalette.whiteText,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SaberPalette.goldAccent,
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: Text(
                        context.tr('distance', args: {'value': distanceString}),
                        style: const TextStyle(
                          color: SaberPalette.whiteText,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SaberPalette.goldAccent,
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            helperFunctions.dialPhoneNumber(
                              widget.tripInfo!.userPhone.toString(),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: Icon(
                              Icons.phone_android_outlined,
                              color: SaberPalette.whiteText,
                              size: 34,
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Text(
                          widget.tripInfo!.userName!,
                          style: const TextStyle(
                            color: SaberPalette.whiteText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SaberPalette.goldAccent,
                    ),

                    const SizedBox(height: 12),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const _RouteIconBadge(
                          icon: Icons.person_pin_circle_rounded,
                          backgroundColor: SaberPalette.goldAccent,
                          iconColor: Colors.black,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            widget.tripInfo!.pickupAddress.toString(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              color: SaberPalette.goldAccent,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        const _RouteIconBadge(
                          icon: Icons.flag_rounded,
                          backgroundColor: SaberPalette.blackBackground,
                          borderColor: SaberPalette.goldAccent,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            widget.tripInfo!.destinationAddress.toString(),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              color: SaberPalette.goldAccent,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SaberPalette.goldAccent,
                    ),

                    const SizedBox(height: 15),

                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (rideStatus == "accepted") {
                            rideStatus = "arrived";

                            setState(() {
                              buttonTitleKey = "start_trip";
                              btnColour = SaberPalette.goldAccent;
                            });

                            FirebaseDatabase.instance
                                .ref()
                                .child("rideRequests")
                                .child(widget.tripInfo!.rideID!)
                                .child("status")
                                .set("arrived");

                            showDialog(
                              barrierDismissible: false,
                              context: context,
                              builder: (BuildContext context) =>
                                  const LoadingDialog(),
                            );

                            await getDirectionDetailsAndDrawPolyline(
                              widget.tripInfo!.pickUpLatLng,
                              widget.tripInfo!.destinationLatLng,
                            );

                            Navigator.pop(context);
                          } else if (rideStatus == "arrived") {
                            setState(() {
                              buttonTitleKey = "end_trip";
                              btnColour = SaberPalette.goldAccent;
                            });

                            rideStatus = "ontrip";

                            FirebaseDatabase.instance
                                .ref()
                                .child("rideRequests")
                                .child(widget.tripInfo!.rideID!)
                                .child("status")
                                .set("ontrip");
                          } else if (rideStatus == "ontrip") {
                            //Trip Finish so END TRIP NOW
                            tripEnd();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: btnColour,
                          padding: const EdgeInsets.symmetric(horizontal: 50),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: Text(
                          context.tr(buttonTitleKey).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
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

class _RouteIconBadge extends StatelessWidget {
  const _RouteIconBadge({
    required this.icon,
    required this.backgroundColor,
    this.iconColor = SaberPalette.goldAccent,
    this.borderColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(
          color: borderColor ?? SaberPalette.goldAccent.withValues(alpha: 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: SaberPalette.goldAccent.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: 24),
    );
  }
}
