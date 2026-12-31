import '../models/active_nearby_available_driver.dart';

class GeoFireAssistant {
  static List<ActiveNearbyAvailableDriver> activeNearbyAvailableDriversList =
      [];
  // حذف سائق غادر النطاق أو أصبح Offline
  static void deleteOfflineDriverFromList(String driverId) {
    int indexNumber = activeNearbyAvailableDriversList.indexWhere(
      (element) => element.driverId == driverId,
    );
    activeNearbyAvailableDriversList.removeAt(indexNumber);
  }

  // تحديث موقع سائق يتحرك في الخريطة
  static void updateActiveNearbyAvailableDriverLocation(
    ActiveNearbyAvailableDriver driver,
  ) {
    int indexNumber = activeNearbyAvailableDriversList.indexWhere(
      (element) => element.driverId == driver.driverId,
    );
    activeNearbyAvailableDriversList[indexNumber].locationLatitude =
        driver.locationLatitude;
    activeNearbyAvailableDriversList[indexNumber].locationLongitude =
        driver.locationLongitude;
  }

  static void updateActiveNearbyAvailableDriverCarType(
    String driverId,
    String carType,
  ) {
    int indexNumber = activeNearbyAvailableDriversList.indexWhere(
      (element) => element.driverId == driverId,
    );
    if (indexNumber != -1) {
      activeNearbyAvailableDriversList[indexNumber].carType = carType;
    }
  }
}
