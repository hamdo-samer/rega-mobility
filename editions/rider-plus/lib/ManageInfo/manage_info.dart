import 'package:flutter/material.dart';
import 'package:users_app/models/address.dart';

class ManageInfo extends ChangeNotifier {
  Address? userPickUpLocation;
  Address? userDropOffLocation;

  // تحديث موقع الركوب
  void updatePickUpLocationAddress(Address userPickUpAddress) {
    userPickUpLocation = userPickUpAddress;
    notifyListeners();
  }

  // تحديث وجهة الوصول
  void updateDropOffLocationAddress(Address? userDropOffAddress) {
    userDropOffLocation = userDropOffAddress;
    notifyListeners();
  }

  // دالة جديدة: تصفير البيانات بعد انتهاء الرحلة أو لإلغاء الطلب
  void clearTripDetails() {
    userDropOffLocation = null;
    notifyListeners();
  }
}
