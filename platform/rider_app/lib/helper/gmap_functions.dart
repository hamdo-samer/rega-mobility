import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/manageInfo/manage_info.dart';
import 'package:rider_app/map_info.dart';
import 'package:http/http.dart' as http;
import 'package:rider_app/models/address.dart';
import 'package:rider_app/models/direction_details.dart';

class GMapFunctions {
  static Future<dynamic> requestAPI(String url) async {
    try {
      final apiResponse = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));
      if (apiResponse.statusCode == 200) {
        final String responseData = apiResponse.body;
        final decodedData = jsonDecode(responseData);
        return decodedData;
      } else {
        return "error";
      }
    } catch (_) {
      return "error";
    }
  }

  static Future<String> getHumanReadableAddressFromGeoGraphicCoOrdinates(
    Position positionUser,
    BuildContext context,
  ) async {
    final String urlGeoCodingApi =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=${positionUser.latitude},${positionUser.longitude}&key=$gMapKey";

    final responseData = await requestAPI(urlGeoCodingApi);

    if (responseData != "error" &&
        responseData["status"] == "OK" &&
        responseData["results"] is List &&
        responseData["results"].isNotEmpty) {
      final Address address = Address();
      address.userAddressInReadableFormat =
          responseData["results"][0]["formatted_address"];
      address.placeID = responseData["results"][0]["place_id"];
      address.placeName = responseData["results"][0]["formatted_address"];
      address.latPosition = positionUser.latitude;
      address.lngPosition = positionUser.longitude;

      Provider.of<ManageInfo>(
        context,
        listen: false,
      ).updatePickUpAddress(address);
      return responseData["results"][0]["formatted_address"];
    }

    return "";
  }

  static Future<DirectionDetails?> fetchDirectionDetailsFromAPI(
    LatLng pickup,
    LatLng destination,
  ) async {
    final String directionDetailsAPIUrl =
        "https://maps.googleapis.com/maps/api/directions/json?destination=${destination.latitude},${destination.longitude}&origin=${pickup.latitude},${pickup.longitude}&key=$gMapKey";

    final directionDetailsAPIResponseData = await requestAPI(
      directionDetailsAPIUrl,
    );

    if (directionDetailsAPIResponseData == "error" ||
        directionDetailsAPIResponseData["status"] != "OK" ||
        directionDetailsAPIResponseData["routes"] is! List ||
        directionDetailsAPIResponseData["routes"].isEmpty) {
      return null;
    }

    final DirectionDetails details = DirectionDetails();
    details.distance =
        directionDetailsAPIResponseData["routes"][0]["legs"][0]["distance"]["text"];
    details.distanceValue =
        directionDetailsAPIResponseData["routes"][0]["legs"][0]["distance"]["value"];

    details.duration =
        directionDetailsAPIResponseData["routes"][0]["legs"][0]["duration"]["text"];
    details.durationValue =
        directionDetailsAPIResponseData["routes"][0]["legs"][0]["duration"]["value"];

    details.encodedPointsForDrawingRoutes =
        directionDetailsAPIResponseData["routes"][0]["overview_polyline"]["points"];

    return details;
  }
}
