import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/map_info.dart';
import 'package:users_app/models/address.dart';
import 'package:users_app/models/predicted_places.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:users_app/widgets/dialogs/progress_dialog.dart';

class PredictedPlacesDesign extends StatefulWidget {
  final PredictedPlaces? predictedPlaces;
  // إضافة دالة اختيارية للتحكم بالضغط من شاشة البحث
  final Function(Address)? onPlaceSelected;

  const PredictedPlacesDesign({
    super.key,
    required this.predictedPlaces,
    this.onPlaceSelected, // استلامها هنا
  });

  @override
  State<PredictedPlacesDesign> createState() => _PredictedPlacesDesignState();
}

class _PredictedPlacesDesignState extends State<PredictedPlacesDesign> {
  Future<void> fetchPlaceDetails(String placeId, BuildContext context) async {
    final locale = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) =>
          ProgressDialog(message: locale.pleaseWait),
    );

    String urlPlaceDetailsAPI =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$gMapKey";

    var response = await http.get(Uri.parse(urlPlaceDetailsAPI));

    if (context.mounted) Navigator.pop(context);

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data["status"] == "OK") {
        Address addressModel = Address();
        addressModel.placeName = data["result"]["name"];
        addressModel.placeID = placeId;
        addressModel.latPosition =
            data["result"]["geometry"]["location"]["lat"];
        addressModel.lngPosition =
            data["result"]["geometry"]["location"]["lng"];
        addressModel.userAddressInReadableFormat =
            data["result"]["formatted_address"];

        // ✅ هنا التعديل الذكي:
        if (widget.onPlaceSelected != null) {
          // إذا تم تمرير دالة خارجية (مثل وضع الحفظ)، نفذها هي فقط
          widget.onPlaceSelected!(addressModel);
        } else {
          // الوضع الافتراضي (طلب الرحلة): حدث الـ Provider واقفل الشاشة
          Provider.of<ManageInfo>(
            context,
            listen: false,
          ).updateDropOffLocationAddress(addressModel);
          Navigator.pop(context, "placeSelected");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // استبدلت ElevatedButton بـ InkWell لتصميم أرقى وسهولة التحكم
      onTap: () {
        if (widget.predictedPlaces?.placeID != null) {
          fetchPlaceDetails(widget.predictedPlaces!.placeID!, context);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.black, // خلفية سوداء متناسقة
          border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.share_location,
              color: Color(0xFFC6A75E),
              size: 24,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.predictedPlaces?.mainText ?? "",
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.predictedPlaces?.secondaryText ?? "",
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.white38),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
