import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/helper/gmap_functions.dart';
import 'package:rider_app/localization/app_localizations.dart';
import 'package:rider_app/map_info.dart';
import 'package:rider_app/models/predicted_places.dart';
import 'package:rider_app/widgets/predicted_places_design.dart';
import '../brand_colors.dart';
import '../manageInfo/manage_info.dart';

class SearchDropOffLocationScreen extends StatefulWidget {
  const SearchDropOffLocationScreen({super.key});

  @override
  State<SearchDropOffLocationScreen> createState() =>
      _SearchDropOffLocationScreenState();
}

class _SearchDropOffLocationScreenState
    extends State<SearchDropOffLocationScreen> {
  List<PredictedPlaces> predictedPlacesListForDestination = [];
  TextEditingController pickUpLocController = TextEditingController();
  TextEditingController dropOffLocController = TextEditingController();

  Future<void> placesAutoCompleteSearch(String getUserInputText) async {
    final String textInputByUser = getUserInputText.trim();

    if (textInputByUser.length > 2) {
      final queryParameters = <String, String>{
        'input': textInputByUser,
        'key': gMapKey,
      };

      final countryFilters = googlePlacesCountries
          .split(',')
          .map((country) => country.trim().toUpperCase())
          .where((country) => country.isNotEmpty)
          .map((country) => 'country:$country')
          .join('|');

      if (countryFilters.isNotEmpty) {
        queryParameters['components'] = countryFilters;
      }

      final urlPlacesAutoCompleteAPI = Uri.https(
        'maps.googleapis.com',
        '/maps/api/place/autocomplete/json',
        queryParameters,
      ).toString();

      final placesAPIResponseData = await GMapFunctions.requestAPI(
        urlPlacesAutoCompleteAPI,
      );

      if (placesAPIResponseData == "error") {
        return;
      }

      if (placesAPIResponseData["status"] == "OK") {
        final jsonPredictedPlacesDataFromAPI =
            placesAPIResponseData["predictions"];
        final predictedPlacesDataFromAPI =
            (jsonPredictedPlacesDataFromAPI as List)
                .map(
                  (predictedPlace) => PredictedPlaces.fromJson(predictedPlace),
                )
                .toList();

        setState(() {
          predictedPlacesListForDestination = predictedPlacesDataFromAPI;
        });
      } else {
        setState(() {
          predictedPlacesListForDestination = [];
        });
      }
    } else {
      setState(() {
        predictedPlacesListForDestination = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final manageInfo = context.watch<ManageInfo>();
    final String userPickupAddress =
        manageInfo.pickUp?.userAddressInReadableFormat?.trim().isNotEmpty ==
            true
        ? manageInfo.pickUp!.userAddressInReadableFormat!.trim()
        : manageInfo.pickUp?.placeName?.trim() ?? "";
    pickUpLocController.text = userPickupAddress;

    return Scaffold(
      backgroundColor: SaberPalette.blackBackground,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Container(
              height: 230,
              color: SaberPalette.cardGrey,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 12,
                  top: 46,
                  right: 16,
                  bottom: 14,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const _SearchIconBadge(
                          icon: Icons.my_location_rounded,
                          backgroundColor: SaberPalette.goldAccent,
                          iconColor: Colors.black,
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: SaberPalette.blackBackground,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: TextField(
                                controller: pickUpLocController,
                                enabled: false,
                                decoration: InputDecoration(
                                  hintText: context.tr('pickup_address'),
                                  fillColor: SaberPalette.cardGrey,
                                  filled: true,
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.only(
                                    left: 11,
                                    top: 9,
                                    bottom: 9,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Stack(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const _SearchIconBadge(
                            icon: Icons.arrow_back_rounded,
                            size: 34,
                            iconSize: 20,
                          ),
                        ),
                        Center(
                          child: Text(
                            context.tr('search_dropoff'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontFamily: "MontserratBold",
                              color: SaberPalette.goldAccent,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const _SearchIconBadge(
                          icon: Icons.flag_rounded,
                          backgroundColor: Color(0xFF191919),
                          borderColor: SaberPalette.goldAccent,
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: SaberPalette.blackBackground,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: TextField(
                                controller: dropOffLocController,
                                onChanged: (getUserInputText) =>
                                    placesAutoCompleteSearch(getUserInputText),
                                decoration: InputDecoration(
                                  hintText: context.tr('search_here'),
                                  fillColor: SaberPalette.cardGrey,
                                  filled: true,
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.only(
                                    left: 11,
                                    top: 9,
                                    bottom: 9,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          predictedPlacesListForDestination.isNotEmpty
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _SearchIconBadge(
                      icon: Icons.touch_app_rounded,
                      size: 48,
                      iconSize: 25,
                      backgroundColor: SaberPalette.goldAccent,
                      iconColor: Colors.black,
                    ),
                    const SizedBox(width: 5),
                    Center(
                      child: Text(
                        context.tr('choose'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: SaberPalette.goldAccent,
                        ),
                      ),
                    ),
                  ],
                )
              : Container(),

          const SizedBox(height: 12),

          if (predictedPlacesListForDestination.isNotEmpty)
            ...predictedPlacesListForDestination.map((prediction) {
              return Card(
                color: SaberPalette.cardGrey,
                child: PredictedPlacesDesign(predictedPlace: prediction),
              );
            }),
        ],
      ),
    );
  }
}

class _SearchIconBadge extends StatelessWidget {
  const _SearchIconBadge({
    required this.icon,
    this.size = 40,
    this.iconSize = 22,
    this.backgroundColor = SaberPalette.cardGrey,
    this.iconColor = SaberPalette.goldAccent,
    this.borderColor,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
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
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }
}
