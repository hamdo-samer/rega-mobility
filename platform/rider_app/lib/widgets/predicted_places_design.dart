import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/map_info.dart';
import 'package:rider_app/models/address.dart';
import 'package:rider_app/models/predicted_places.dart';

import '../brand_colors.dart';
import '../helper/gmap_functions.dart';
import '../manageInfo/manage_info.dart';
import 'loading_dialog.dart';

class PredictedPlacesDesign extends StatefulWidget {
  final PredictedPlaces predictedPlace;
  const PredictedPlacesDesign({super.key, required this.predictedPlace});

  @override
  State<PredictedPlacesDesign> createState() => _PredictedPlacesDesignState();
}

class _PredictedPlacesDesignState extends State<PredictedPlacesDesign> {
  Future<void> retrievePlaceDetails(String destinationPlaceID) async {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => const LoadingDialog(),
    );

    final String placeDetailsAPIUrl =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$destinationPlaceID&key=$gMapKey";
    final placeDetailsAPIResponseData = await GMapFunctions.requestAPI(
      placeDetailsAPIUrl,
    );

    Navigator.pop(context);

    if (placeDetailsAPIResponseData == "error") {
      return;
    }

    if (placeDetailsAPIResponseData["status"] == "OK") {
      final Address address = Address();
      address.placeName = placeDetailsAPIResponseData["result"]["name"];
      address.latPosition =
          placeDetailsAPIResponseData["result"]["geometry"]["location"]["lat"];
      address.lngPosition =
          placeDetailsAPIResponseData["result"]["geometry"]["location"]["lng"];
      address.placeID = destinationPlaceID;

      Provider.of<ManageInfo>(
        context,
        listen: false,
      ).updateDestinationDropOffAddress(address);

      Navigator.pop(context, "destinationSelected");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        retrievePlaceDetails(widget.predictedPlace.placeID.toString());
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: SaberPalette.cardGrey,
        foregroundColor: SaberPalette.whiteText,
        side: BorderSide(
          color: SaberPalette.goldAccent.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: SaberPalette.goldAccent.withValues(alpha: 0.14),
                  border: Border.all(
                    color: SaberPalette.goldAccent.withValues(alpha: 0.42),
                  ),
                ),
                child: const Icon(
                  Icons.search_rounded,
                  color: SaberPalette.goldAccent,
                  size: 22,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.predictedPlace.mainText.toString(),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        color: SaberPalette.whiteText,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      widget.predictedPlace.secondaryText.toString(),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: SaberPalette.whiteText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
