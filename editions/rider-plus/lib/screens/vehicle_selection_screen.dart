import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_app/ManageInfo/manage_info.dart';
import 'package:users_app/helper/form_validator.dart';
import 'package:users_app/helper/gmap_functions.dart';
import 'package:users_app/helper/snackbar.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/screens/chat_screen.dart';
import 'package:users_app/user_info.dart';
import 'package:users_app/widgets/dialogs/progress_dialog.dart';

// تعريف خيارات السيارات بأسلوب برمجي نظيف
class VehicleOption {
  const VehicleOption({
    required this.id,
    required this.titleKey,
    required this.assetPath,
    required this.multiplier,
  });

  final String id;
  final String titleKey;
  final String assetPath;
  final double multiplier;
}

class VehicleSelectionScreen extends StatefulWidget {
  const VehicleSelectionScreen({super.key, required this.routeDetails});

  final RouteDetails routeDetails;

  @override
  State<VehicleSelectionScreen> createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  static const double _baseFare = 10.0;
  static const double _perKmRate = 2.0;

  // قائمة الخيارات مع مراعاة أسماء الصور في الـ assets
  final List<VehicleOption> _vehicleOptions = const [
    VehicleOption(
      id: 'x',
      titleKey: 'car_x',
      assetPath: 'assets/images/uberx.png',
      multiplier: 1.0,
    ),
    VehicleOption(
      id: 'xl',
      titleKey: 'car_xl',
      assetPath: 'assets/images/uberxl.png',
      multiplier: 1.3,
    ),
    VehicleOption(
      id: 'suv',
      titleKey: 'car_suv',
      assetPath: 'assets/images/uberSUV.png',
      multiplier: 1.6,
    ),
    VehicleOption(
      id: 'sport',
      titleKey: 'sport_car',
      assetPath: 'assets/images/sportscar.png',
      multiplier: 2.0,
    ),
  ];

  int _selectedIndex = -1; // -1 تعني لم يتم الاختيار بعد

  // دالة حساب السعر المقترح
  double _priceFor(int index) {
    final distanceKm = widget.routeDetails.distanceMeters / 1000.0;
    final car = _vehicleOptions[index];
    return (_baseFare + distanceKm * _perKmRate) * car.multiplier;
  }

  // ترجمة مفاتيح السيارات
  String _getCarTitle(AppLocalizations locale, String key) {
    if (key == 'car_x') return locale.car_x;
    if (key == 'car_xl') return locale.car_xl;
    if (key == 'car_suv') return locale.car_suv;
    if (key == 'sport_car') return locale.sport_car;
    return key;
  }

  Future<void> _checkPhoneAndRequest() async {
    final locale = AppLocalizations.of(context)!;
    if (phoneOfUser.isNotEmpty) {
      await _submitRideRequest(locale);
    } else {
      _showPhoneRequiredSheet(locale);
    }
  }

  // نافذة طلب رقم الهاتف في حال عدم وجوده
  void _showPhoneRequiredSheet(AppLocalizations locale) {
    final TextEditingController phoneInputController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D1F22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.phoneRequiredTitle,
              style: const TextStyle(
                color: Color(0xFFC6A75E),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneInputController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: locale.enterPhoneNumber,
                labelStyle: const TextStyle(color: Color(0xFFC6A75E)),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC6A75E)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC6A75E)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                String phone = phoneInputController.text.trim();
                if (FormValidator.isRealPhoneNumber(phone)) {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    bool isUnique = await FormValidator.isPhoneUnique(
                      phone,
                      user.uid,
                    );
                    if (!ctx.mounted) return;
                    if (!isUnique) {
                      displaySnackBar(locale.phoneAlreadyExists, ctx);
                      return;
                    }
                    await FirebaseDatabase.instance
                        .ref()
                        .child('users')
                        .child(user.uid)
                        .update({'phone': phone});
                    phoneOfUser = phone;
                    Navigator.pop(ctx);
                    await _submitRideRequest(locale);
                  }
                } else {
                  displaySnackBar(locale.errorPhone, ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC6A75E),
                foregroundColor: Colors.black,
              ),
              child: Text(locale.savePhone),
            ),
          ],
        ),
      ),
    );
  }

  // إرسال الطلب لـ Firebase
  Future<void> _submitRideRequest(AppLocalizations locale) async {
    final manageInfo = Provider.of<ManageInfo>(context, listen: false);
    final pickUp = manageInfo.userPickUpLocation;
    final dropOff = manageInfo.userDropOffLocation;
    final user = FirebaseAuth.instance.currentUser;
    if (pickUp == null || dropOff == null || user == null) return;

    // Phone Guard: Check if phoneOfUser is empty
    if (phoneOfUser.isEmpty) {
      await _showPhoneInputDialog(locale);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => const ProgressDialog(),
    );

    final car = _vehicleOptions[_selectedIndex];
    final price = _priceFor(_selectedIndex);
    final db = FirebaseDatabase.instance.ref();
    final newRequestRef = db.child('rideRequests').push();
    final requestId = newRequestRef.key;

    Map rideData = {
      'id': requestId,
      'riderId': user.uid,
      'riderName': nameOfUser,
      'riderPhone': phoneOfUser,
      'carType': car.id,
      'proposedFare': price.round(),
      'status': 'searching',
      'pickup': {
        'address': pickUp.placeName,
        'lat': pickUp.latPosition,
        'lng': pickUp.lngPosition,
      },
      'dropoff': {
        'address': dropOff.placeName,
        'lat': dropOff.latPosition,
        'lng': dropOff.lngPosition,
      },
      'route': {
        'distanceText': widget.routeDetails.distanceText,
        'durationText': widget.routeDetails.durationText,
      },
      'createdAt': ServerValue.timestamp,
    };

    await newRequestRef.set(rideData);
    if (!mounted) return;
    Navigator.pop(context); // إغلاق ProgressDialog

    await _showBiddingSheet(locale, newRequestRef, requestId!);
  }

  // نافذة المزايدة (Bidding Sheet)
  Future<void> _showBiddingSheet(
    AppLocalizations locale,
    DatabaseReference requestRef,
    String requestId,
  ) async {
    final price = _priceFor(_selectedIndex);
    final TextEditingController fareController = TextEditingController(
      text: price.round().toString(),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D1F22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          // مهم جداً لتحديث الواجهة داخل الـ Sheet
          builder: (context, setSheetState) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  locale.biddingTitle,
                  style: const TextStyle(
                    color: Color(0xFFC6A75E),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: fareController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: locale.proposedFare,
                    labelStyle: const TextStyle(color: Color(0xFFC6A75E)),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFC6A75E)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async => await requestRef.update({
                    'proposedFare':
                        int.tryParse(fareController.text) ?? price.round(),
                  }),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC6A75E),
                    foregroundColor: Colors.black,
                  ),
                  child: Text(locale.confirmBid),
                ),
                const Divider(color: Colors.white24, height: 32),
                Text(
                  locale.driverBids,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 200,
                  child: StreamBuilder<DatabaseEvent>(
                    stream: requestRef.child('bids').onValue,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData ||
                          snapshot.data!.snapshot.value == null) {
                        return Center(
                          child: Text(
                            locale.noBidsYet,
                            style: const TextStyle(color: Colors.white54),
                          ),
                        );
                      }
                      final value = snapshot.data!.snapshot.value as Map;
                      final bids = value.entries.toList();
                      return ListView.builder(
                        itemCount: bids.length,
                        itemBuilder: (context, index) {
                          final bid = bids[index].value as Map;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              title: Text(
                                bid['driverName'] ?? "Driver",
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                "\$ ${bid['price']}",
                                style: const TextStyle(
                                  color: Color(0xFFC6A75E),
                                ),
                              ),
                              trailing: ElevatedButton(
                                onPressed: () async {
                                  await requestRef.update({
                                    'status': 'accepted',
                                    'driverId': bid['driverId'],
                                    'acceptedPrice': bid['price'],
                                    'driver_details':
                                        bid['driver_details'], // لنقل بيانات السائق فوراً
                                  });
                                  if (!context.mounted) return;
                                  Navigator.pop(ctx); // إغلاق الـ Sheet
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ChatScreen(rideRequestId: requestId),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFC6A75E),
                                  foregroundColor: Colors.black,
                                ),
                                child: Text(locale.bidAccepted),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPhoneInputDialog(AppLocalizations locale) async {
    final TextEditingController phoneController = TextEditingController();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0D1F22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            locale.phoneRequiredTitle,
            style: const TextStyle(color: Color(0xFFC6A75E)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                locale.phoneRequiredBody,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: phoneController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: locale.enterPhoneNumber,
                  hintStyle: const TextStyle(color: Colors.white30),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFC6A75E)),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFFC6A75E),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                locale.back,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC6A75E),
              ),
              onPressed: () async {
                String phone = phoneController.text.trim();
                if (phone.isNotEmpty) {
                  // Update phone in Firebase
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    await FirebaseDatabase.instance
                        .ref()
                        .child("users")
                        .child(user.uid)
                        .update({"phone": phone});
                    phoneOfUser = phone;
                  }
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  // Retry submitting ride request
                  await _submitRideRequest(locale);
                }
              },
              child: Text(
                locale.next,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          locale.chooseCar,
          style: const TextStyle(
            color: Color(0xFFC6A75E),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFC6A75E)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // عرض خيارات السيارات
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _vehicleOptions.length,
              itemBuilder: (context, index) {
                final car = _vehicleOptions[index];
                final isSelected = index == _selectedIndex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 150,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1F22),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFC6A75E)
                            : Colors.white10,
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFFC6A75E).withOpacity(0.2),
                                blurRadius: 10,
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(car.assetPath, height: 60),
                        const SizedBox(height: 10),
                        Text(
                          _getCarTitle(locale, car.titleKey),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$ ${_priceFor(index).round()}",
                          style: const TextStyle(
                            color: Color(0xFFC6A75E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const Spacer(),

          // تفاصيل المسار
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRouteInfo(
                  Icons.straighten,
                  widget.routeDetails.distanceText,
                ),
                _buildRouteInfo(
                  Icons.access_time,
                  widget.routeDetails.durationText,
                ),
              ],
            ),
          ),

          // زر الطلب الذهبي
          Padding(
            padding: const EdgeInsets.all(24),
            child: ElevatedButton(
              onPressed: _selectedIndex == -1 ? null : _checkPhoneAndRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC6A75E),
                disabledBackgroundColor: Colors.white12,
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                _selectedIndex == -1 ? "اختر سيارة أولاً" : locale.requestRide,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFC6A75E), size: 20),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}
