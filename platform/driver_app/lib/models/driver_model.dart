class DriverModel {
  const DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.carType,
    required this.carModel,
    required this.carColor,
    required this.carNumber,
    required this.status,
    required this.earnings,
    required this.walletBalance,
    required this.fcmToken,
    required this.profilePhotoUrl,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String carType;
  final String carModel;
  final String carColor;
  final String carNumber;
  final String status;
  final double earnings;
  final double walletBalance;
  final String fcmToken;
  final String profilePhotoUrl;

  factory DriverModel.fromSnapshotValue(Object? value, {String id = ''}) {
    if (value is! Map) {
      return DriverModel.empty(id: id);
    }
    return DriverModel.fromJson(Map<Object?, Object?>.from(value), id: id);
  }

  factory DriverModel.fromJson(Map<Object?, Object?> json, {String id = ''}) {
    return DriverModel(
      id: _string(json['id'], fallback: id),
      name: _string(json['name']),
      phone: _string(json['phone']),
      email: _string(json['email']),
      carType: _string(json['carType']),
      carModel: _string(json['carModel']),
      carColor: _string(json['carColor']),
      carNumber: _string(json['carNumber']),
      status: _string(json['status'], fallback: 'pending'),
      earnings: _double(json['earnings']),
      walletBalance: _double(json['walletBalance']),
      fcmToken: _string(json['fcmToken']),
      profilePhotoUrl: _string(json['profilePhotoUrl']),
    );
  }

  factory DriverModel.empty({String id = ''}) {
    return DriverModel(
      id: id,
      name: '',
      phone: '',
      email: '',
      carType: '',
      carModel: '',
      carColor: '',
      carNumber: '',
      status: 'pending',
      earnings: 0,
      walletBalance: 0,
      fcmToken: '',
      profilePhotoUrl: '',
    );
  }

  static String _string(Object? value, {String fallback = ''}) {
    return value?.toString() ?? fallback;
  }

  static double _double(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
