import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class VehicleSelectionSheet extends StatefulWidget {
  final Function(int) onVehicleSelected;
  final String distance;
  final String duration;

  const VehicleSelectionSheet({
    super.key,
    required this.onVehicleSelected,
    required this.distance,
    required this.duration,
  });

  @override
  State<VehicleSelectionSheet> createState() => _VehicleSelectionSheetState();
}

class _VehicleSelectionSheetState extends State<VehicleSelectionSheet> {
  // -1 تعني لم يتم اختيار أي سيارة بعد
  int selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    // القوائم الخاصة بالبيانات
    List<String> carNames = [
      locale.car_x,
      locale.car_xl,
      locale.car_suv,
      locale.sport_car,
    ];

    List<String> carImages = [
      'uberx.png',
      'uberxl.png',
      'uberSUV.png',
      'sportscar.png',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F22), // الخلفية الداكنة المتفق عليها
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // مقبض النافذة العلوي (للجمالية)
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 15),

          Text(
            locale.chooseCar,
            style: const TextStyle(
              color: Color(0xFFC6A75E),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          // قائمة السيارات الأفقية
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 105,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: selectedIndex == index
                        ? Colors.white.withOpacity(0.05)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: selectedIndex == index
                          ? const Color(0xFFC6A75E)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/images/${carImages[index]}",
                        height: 50,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        carNames[index],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "\$ ${(15 + index * 5)}",
                        style: const TextStyle(
                          color: Color(0xFFC6A75E),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // تفاصيل المسافة والوقت
          Text(
            "${locale.estimatedDistance}: ${widget.distance} | ${locale.estimatedTime}: ${widget.duration}",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 20),

          // الزر الذهبي لإنشاء الطلب
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: ElevatedButton(
              onPressed: selectedIndex == -1
                  ? null
                  : () => widget.onVehicleSelected(selectedIndex),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC6A75E),
                disabledBackgroundColor: Colors.white10,
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                selectedIndex == -1
                    ? locale.selectCarFirst
                    : locale.requestRide,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
