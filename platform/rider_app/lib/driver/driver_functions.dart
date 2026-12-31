import '../models/nearest_online_drivers.dart';

class DriverFunctions {
  static List<NearestOnlineDrivers> nearestOnlineDriversList = [];

  static void updateNearestOnlineDriversLocation(
    NearestOnlineDrivers nearestOnlineDriverInfo,
  ) {
    final int index = nearestOnlineDriversList.indexWhere(
      (driver) => driver.driverKey == nearestOnlineDriverInfo.driverKey,
    );

    if (index < 0) {
      nearestOnlineDriversList.add(nearestOnlineDriverInfo);
      return;
    }

    nearestOnlineDriversList[index].driverLatitude =
        nearestOnlineDriverInfo.driverLatitude;
    nearestOnlineDriversList[index].driverLongitude =
        nearestOnlineDriverInfo.driverLongitude;
  }

  static void deleteDriverFromList(String exitedDriverKey) {
    final int index = nearestOnlineDriversList.indexWhere(
      (driver) => driver.driverKey == exitedDriverKey,
    );

    if (index >= 0) {
      nearestOnlineDriversList.removeAt(index);
    }
  }
}
