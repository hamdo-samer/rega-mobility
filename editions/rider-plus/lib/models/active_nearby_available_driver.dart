class ActiveNearbyAvailableDriver {
  String? driverId;
  double? locationLatitude;
  double? locationLongitude;
  String? carType; // هذا المتغير سيحدد أي أيقونة ستظهر (سبورت أو غيرها)

  ActiveNearbyAvailableDriver({
    this.driverId,
    this.locationLatitude,
    this.locationLongitude,
    this.carType,
  });
}
