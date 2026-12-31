import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/helper/snackbar.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/map_info.dart';
import 'package:users_app/models/address.dart';
import 'package:users_app/models/predicted_places.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:users_app/screens/saved_places_screen.dart';

class SearchDropOffLocationScreen extends StatefulWidget {
  const SearchDropOffLocationScreen({super.key});

  @override
  State<SearchDropOffLocationScreen> createState() =>
      _SearchDropOffLocationScreenState();
}

class _SearchDropOffLocationScreenState
    extends State<SearchDropOffLocationScreen> {
  TextEditingController pickUpController = TextEditingController();
  TextEditingController destinationController = TextEditingController();
  TextEditingController saveNameController = TextEditingController();

  List<PredictedPlaces> predictionsList = [];
  Address? selectedAddressToSave;
  bool isAddingNewPlace = false;

  // ✅ جلب تفاصيل الموقع للحفظ (لا يغلق الشاشة)
  void getPlaceDetailsForSaving(String placeId) async {
    String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$gMapKey";
    var response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      if (json["status"] == "OK") {
        setState(() {
          selectedAddressToSave = Address();
          selectedAddressToSave!.userAddressInReadableFormat =
              json["result"]["formatted_address"];
          selectedAddressToSave!.latPosition =
              json["result"]["geometry"]["location"]["lat"];
          selectedAddressToSave!.lngPosition =
              json["result"]["geometry"]["location"]["lng"];
          // نضع العنوان المختار في حقل البحث للتأكيد
          destinationController.text =
              selectedAddressToSave!.userAddressInReadableFormat!;
          predictionsList = []; // مسح القائمة لإظهار واجهة التسمية
        });
      }
    }
  }

  // ✅ جلب تفاصيل الموقع للطلب (يغلق الشاشة ويذهب للخريطة)
  void getPlaceDetailsForDirection(String placeId) async {
    String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$gMapKey";
    var response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      if (json["status"] == "OK") {
        Address dropOff = Address();
        dropOff.userAddressInReadableFormat =
            json["result"]["formatted_address"];
        dropOff.latPosition = json["result"]["geometry"]["location"]["lat"];
        dropOff.lngPosition = json["result"]["geometry"]["location"]["lng"];

        Provider.of<ManageInfo>(
          context,
          listen: false,
        ).updateDropOffLocationAddress(dropOff);
        if (!mounted) return;
        Navigator.pop(context, "obtained"); // العودة لفتح نافذة السيارة
      }
    }
  }

  Future<void> placesAutoCompleteSearch(String textInputByUser) async {
    if (textInputByUser.length > 2) {
      String url =
          "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$textInputByUser&key=$gMapKey&components=country:tr|country:sy|country:iq";
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data["status"] == "OK") {
          var listP = (data["predictions"] as List)
              .map((item) => PredictedPlaces.fromJson(item))
              .toList();
          setState(() => predictionsList = listP);
        }
      }
    } else {
      setState(() => predictionsList = []);
    }
  }

  void _finalSaveToFirebase(AppLocalizations locale) {
    if (saveNameController.text.trim().isEmpty ||
        selectedAddressToSave == null) {
      displaySnackBar(locale.errorRequired, context);
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    FirebaseDatabase.instance
        .ref("users/${user!.uid}/favorites/${saveNameController.text.trim()}")
        .set({
          "address": selectedAddressToSave!.userAddressInReadableFormat,
          "latitude": selectedAddressToSave!.latPosition,
          "longitude": selectedAddressToSave!.lngPosition,
        });
    setState(() {
      isAddingNewPlace = false;
      selectedAddressToSave = null;
      saveNameController.clear();
      destinationController.clear();
    });
    displaySnackBar(locale.profileUpdated, context);
  }

  Future<void> _useSavedPlace(String placeKey, Map value) async {
    Address dropOff = Address();
    dropOff.userAddressInReadableFormat = value['address'];
    dropOff.latPosition = double.parse(value['latitude'].toString());
    dropOff.lngPosition = double.parse(value['longitude'].toString());

    Provider.of<ManageInfo>(
      context,
      listen: false,
    ).updateDropOffLocationAddress(dropOff);
    if (!mounted) return;
    Navigator.pop(context, "obtained");
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    pickUpController.text =
        Provider.of<ManageInfo>(
          context,
        ).userPickUpLocation?.userAddressInReadableFormat ??
        "";

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
              left: 20,
              top: 50,
              right: 20,
              bottom: 20,
            ),
            decoration: const BoxDecoration(color: Color(0xFF0D1F22)),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (isAddingNewPlace) {
                          setState(() {
                            isAddingNewPlace = false;
                            selectedAddressToSave = null;
                            predictionsList = [];
                            destinationController.clear();
                          });
                        } else {
                          Provider.of<ManageInfo>(
                            context,
                            listen: false,
                          ).updateDropOffLocationAddress(null);
                          Navigator.pop(context);
                        }
                      },
                      child: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFFC6A75E),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          isAddingNewPlace
                              ? locale.savedPlaces
                              : locale.setDropOffLocation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                if (isAddingNewPlace) ...[
                  _buildSearchField(
                    controller: destinationController,
                    hint: locale.searchHere,
                    icon: Icons.search,
                    autofocus: true,
                    onChanged: (v) => placesAutoCompleteSearch(v),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    onTap: () {
                      setState(() {
                        selectedAddressToSave = Provider.of<ManageInfo>(
                          context,
                          listen: false,
                        ).userPickUpLocation;
                        destinationController.text =
                            selectedAddressToSave!.userAddressInReadableFormat!;
                        predictionsList = [];
                      });
                    },
                    leading: const Icon(
                      Icons.my_location,
                      color: Color(0xFFC6A75E),
                    ),
                    title: Text(
                      locale.myLocation,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ] else ...[
                  _buildSearchField(
                    controller: pickUpController,
                    hint: locale.myLocation,
                    icon: Icons.my_location,
                    enabled: false,
                  ),
                  const SizedBox(height: 15),
                  _buildSearchField(
                    controller: destinationController,
                    hint: locale.whereTo,
                    icon: Icons.location_on,
                    autofocus: true,
                    onChanged: (v) => placesAutoCompleteSearch(v),
                  ),
                ],

                const SizedBox(height: 20),

                if (!isAddingNewPlace)
                  SizedBox(
                    height: 40,
                    child: StreamBuilder(
                      stream: FirebaseDatabase.instance
                          .ref(
                            "users/${FirebaseAuth.instance.currentUser!.uid}/favorites",
                          )
                          .onValue,
                      builder: (context, snapshot) {
                        List<Widget> favs = [];
                        favs.add(
                          _buildActionButton(
                            locale.savedPlaces,
                            Icons.add,
                            () => setState(() => isAddingNewPlace = true),
                            isGold: true,
                          ),
                        );
                        favs.add(
                          _buildActionButton(
                            locale.otherPlaces,
                            Icons.list,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (c) => const SavedPlacesScreen(),
                                ),
                              );
                            },
                            isGold: false,
                          ),
                        );

                        if (snapshot.hasData &&
                            snapshot.data!.snapshot.value != null) {
                          Map data = snapshot.data!.snapshot.value as Map;
                          data.forEach(
                            (key, value) => favs.add(
                              _buildDynamicChip(
                                key,
                                () => _useSavedPlace(key, value),
                              ),
                            ),
                          );
                        }
                        return ListView(
                          scrollDirection: Axis.horizontal,
                          children: favs,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          Expanded(
            child: isAddingNewPlace && selectedAddressToSave != null
                ? _buildNamingUI(locale)
                : predictionsList.isNotEmpty
                ? // استبدل جزء الـ ListView.separated في ملف البحث بهذا الكود:
                  ListView.separated(
                    padding: const EdgeInsets.all(15),
                    itemCount: predictionsList.length,
                    separatorBuilder: (c, i) =>
                        const Divider(color: Colors.white12),
                    itemBuilder: (context, index) {
                      return ListTile(
                        onTap: () {
                          // ✅ هذا هو الفاصل السحري بين الحفظ والطلب
                          if (isAddingNewPlace) {
                            // وضع الإضافة: نرسل الـ ID لدالة الحفظ فقط
                            getPlaceDetailsForSaving(
                              predictionsList[index].placeID!,
                            );
                          } else {
                            // وضع الطلب: نرسل الـ ID لدالة الاتجاهات
                            getPlaceDetailsForDirection(
                              predictionsList[index].placeID!,
                            );
                          }
                        },
                        leading: const Icon(
                          Icons.share_location,
                          color: Color(0xFFC6A75E),
                        ),
                        title: Text(
                          predictionsList[index].mainText ?? "",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          predictionsList[index].secondaryText ?? "",
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  )
                : Container(),
          ),
        ],
      ),
    );
  }

  Widget _buildNamingUI(AppLocalizations locale) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.chooseLocation,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  selectedAddressToSave!.userAddressInReadableFormat!,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: saveNameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "${locale.home}...",
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFC6A75E)),
              ),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => selectedAddressToSave = null),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.all(15),
                  ),
                  child: Text(
                    locale.back,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _finalSaveToFirebase(locale),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC6A75E),
                    padding: const EdgeInsets.all(15),
                  ),
                  child: Text(
                    locale.next,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    VoidCallback onTap, {
    required bool isGold,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isGold ? const Color(0xFFC6A75E) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isGold ? null : Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isGold ? Colors.black : Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isGold ? Colors.black : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC6A75E).withOpacity(0.3)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool enabled = true,
    bool autofocus = false,
    Function(String)? onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFC6A75E), size: 22),
        const SizedBox(width: 15),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: controller,
              enabled: enabled,
              autofocus: autofocus,
              onChanged: onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white38),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
