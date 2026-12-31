import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../widgets/custom_text_field.dart';
import 'verification_screen.dart';

class CarInfoScreen extends StatefulWidget {
  // استقبال البيانات الشخصية من الصفحة الأولى (Signup)
  final String name, phone, email, pass;

  const CarInfoScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.email,
    required this.pass,
  });

  @override
  State<CarInfoScreen> createState() => _CarInfoPageState();
}

class _CarInfoPageState extends State<CarInfoScreen> {
  // المتحكمات بالنصوص (Controllers)
  final TextEditingController modelController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController numberController = TextEditingController();

  // متغير نوع السيارة المختار
  String? selectedCarType;

  @override
  Widget build(BuildContext context) {
    var locale = AppLocalizations.of(context)!;
    
    // قائمة أنواع السيارات المتوفرة (مطابقة لمفاتيح ملفات الـ ARB والترجمة)
    List<String> carTypesList = ["car-x", "car-xl", "car-suv", "sports"];

    return Scaffold(
      body: Stack(
        children: [
          // الخلفية (اللون الزيتي الداكن الخاص بهوية REGA)
          Container(color: const Color(0xFF0D1F22)),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  // أيقونة الرجوع للخلف
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFC6A75E)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const SizedBox(height: 20),
                          const Icon(Icons.directions_car, size: 80, color: Color(0xFFC6A75E)),
                          const SizedBox(height: 10),
                          Text(
                            locale.car_info,
                            style: const TextStyle(
                              fontSize: 24, 
                              fontWeight: FontWeight.bold, 
                              color: Color(0xFFC6A75E),
                            ),
                          ),
                          const SizedBox(height: 40),

                          // حقل إدخال موديل السيارة
                          CustomTextField(
                            controller: modelController,
                            labelText: locale.carModel,
                            iconData: Icons.model_training,
                          ),
                          const SizedBox(height: 10),

                          // حقل إدخال لون السيارة
                          CustomTextField(
                            controller: colorController,
                            labelText: locale.carColor,
                            iconData: Icons.color_lens,
                          ),
                          const SizedBox(height: 10),

                          // حقل إدخال رقم اللوحة
                          CustomTextField(
                            controller: numberController,
                            labelText: locale.carNumber,
                            iconData: Icons.numbers,
                          ),

                          const SizedBox(height: 10),

                          // قائمة منسدلة (Dropdown) لاختيار فئة السيارة بتصميم متناسق
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              border: Border.all(color: Colors.white24),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedCarType,
                                hint: Text(locale.carType, style: const TextStyle(color: Colors.white70)),
                                isExpanded: true,
                                dropdownColor: const Color(0xFF0D1F22),
                                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFC6A75E)),
                                items: carTypesList.map((String value) {
                                  // تحويل القيم البرمجية إلى نصوص مترجمة تظهر للمستخدم
                                  String displayName;
                                  if (value == "car-x") displayName = locale.car_x;
                                  else if (value == "car-xl") displayName = locale.car_xl;
                                  else if (value == "car-suv") displayName = locale.car_suv;
                                  else displayName = locale.sports;

                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(displayName, style: const TextStyle(color: Colors.white)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedCarType = newValue;
                                  });
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          // زر الانتقال للمرحلة الأخيرة (رفع الصور والتوثيق)
                          ElevatedButton(
                            onPressed: () {
                              // التحقق من ملء البيانات الأساسية قبل الانتقال
                              if (modelController.text.trim().isNotEmpty && 
                                  selectedCarType != null && 
                                  numberController.text.trim().isNotEmpty) {
                                
                                Navigator.push(context, MaterialPageRoute(builder: (c) => VerificationScreen(
                                  name: widget.name,
                                  phone: widget.phone,
                                  email: widget.email,
                                  pass: widget.pass,
                                  carModel: modelController.text.trim(),
                                  carColor: colorController.text.trim(),
                                  carNumber: numberController.text.trim(),
                                  carType: selectedCarType!,
                                )));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("يرجى ملء جميع الحقول المطلوبة"))
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC6A75E),
                              minimumSize: const Size(double.infinity, 55),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 5,
                            ),
                            child: Text(
                              locale.next.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.black, 
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}