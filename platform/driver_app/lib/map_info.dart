import 'package:google_maps_flutter/google_maps_flutter.dart';

const String gMapKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

const String googlePlacesCountries = String.fromEnvironment(
  'GOOGLE_PLACES_COUNTRIES',
  defaultValue: 'IQ,TR,SY',
);

const CameraPosition defaultLocation = CameraPosition(
  target: LatLng(37.42796133580664, -122.085749655962),
  zoom: 14.4746,
);
