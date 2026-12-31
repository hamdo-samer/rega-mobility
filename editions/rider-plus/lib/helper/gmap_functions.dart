import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/map_info.dart';
import 'package:users_app/models/address.dart';
import 'package:users_app/user_info.dart';

class RouteDetails {
  RouteDetails({
    required this.polylinePoints,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
  });

  final List<LatLng> polylinePoints;
  final int distanceMeters;
  final int durationSeconds;
  final String distanceText;
  final String durationText;
}

class GMapFunctions {
  /// دالة تحويل الإحداثيات الجغرافية إلى عنوان باللغة المختارة
  static Future<Address> getHumanReadableAddressFromGeoGraphicCoOrdinates(
    Position positionUser,
    BuildContext context,
  ) async {
    // جلب كود اللغة الحالي (ar, tr, en)
    final locale = Localizations.localeOf(context);

    Address userAddressModel = Address();

    // إضافة وسيط language لضمان عودة العنوان باللغة المختارة
    final urlGeoCodingApi =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=${positionUser.latitude},${positionUser.longitude}&key=$gMapKey&language=${locale.languageCode}";

    try {
      final response = await http.get(Uri.parse(urlGeoCodingApi));

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse["status"] == "OK") {
          final results = decodedResponse["results"];

          userAddressModel.placeID = results[0]["place_id"];
          userAddressModel.latPosition = positionUser.latitude;
          userAddressModel.lngPosition = positionUser.longitude;

          // البحث عن عنوان لا يحتوي على Plus Code ليكون أكثر وضوحاً
          for (final result in results) {
            if (!(result["types"] as List).contains("plus_code")) {
              userAddressModel.userAddressInReadableFormat =
                  result["formatted_address"];
              break;
            }
          }

          // جلب اسم الحي أو المنطقة
          if (results[0]["address_components"].length > 1) {
            userAddressModel.placeName =
                results[0]["address_components"][1]["long_name"];
          } else {
            userAddressModel.placeName = "Current Location";
          }

          addressOfUser = userAddressModel.userAddressInReadableFormat!;

          if (!context.mounted) return userAddressModel;

          Provider.of<ManageInfo>(
            context,
            listen: false,
          ).updatePickUpLocationAddress(userAddressModel);
        }
      }
    } catch (e) {
      debugPrint("Geocoding Exception: $e");
    }

    return userAddressModel;
  }

  /// دالة إحضار تفاصيل الطريق مع دعم اللغة للـ distanceText و durationText
  static Future<RouteDetails?> getRouteDetails(
    LatLng origin,
    LatLng destination,
    BuildContext context, // أضفنا context هنا لجلب اللغة
  ) async {
    final locale = Localizations.localeOf(context);

    final urlDirectionsApi =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&mode=driving"
        "&key=$gMapKey"
        "&language=${locale.languageCode}"; // إضافة اللغة هنا

    try {
      final response = await http.get(Uri.parse(urlDirectionsApi));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded["status"] != "OK") return null;

      final route = decoded["routes"][0];
      final leg = route["legs"][0];

      final encodedPolyline = route["overview_polyline"]["points"] as String;
      final polylinePoints = PolylinePoints.decodePolyline(
        encodedPolyline,
      ).map((p) => LatLng(p.latitude, p.longitude)).toList();

      return RouteDetails(
        polylinePoints: polylinePoints,
        distanceMeters: leg["distance"]["value"] as int,
        durationSeconds: leg["duration"]["value"] as int,
        distanceText:
            leg["distance"]["text"] as String, // سيظهر الآن بالعربية أو التركية
        durationText:
            leg["duration"]["text"] as String, // سيظهر الآن بالعربية أو التركية
      );
    } catch (e) {
      debugPrint("Directions Exception: $e");
      return null;
    }
  }
}
