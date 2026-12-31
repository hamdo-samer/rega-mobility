enum RideStatus {
  newRide('new'),
  waiting('waiting'),
  accepted('accepted'),
  arrived('arrived'),
  onTrip('ontrip'),
  ended('ended'),
  cancelled('cancelled'),
  timeout('timeout');

  const RideStatus(this.value);
  final String value;

  static RideStatus fromValue(String value) {
    return RideStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => RideStatus.newRide,
    );
  }
}

enum CarType {
  carX('CarX'),
  carXL('CarXL'),
  carSUV('CarSUV'),
  sportsCar('SportsCar');

  const CarType(this.value);
  final String value;

  static CarType fromValue(String value) {
    return CarType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CarType.carX,
    );
  }
}

enum AdminRole {
  owner('owner'),
  operations('operations'),
  finance('finance'),
  support('support');

  const AdminRole(this.value);
  final String value;
}

enum LedgerDirection {
  credit('credit'),
  debit('debit');

  const LedgerDirection(this.value);
  final String value;
}
