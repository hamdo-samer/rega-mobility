import 'package:meta/meta.dart';
import '../enums.dart';

@immutable
class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.carType,
    required this.carModel,
    required this.carColor,
    required this.carNumber,
    this.earnings = 0,
    this.verificationStatus = 'pending',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final CarType carType;
  final String carModel;
  final String carColor;
  final String carNumber;
  final double earnings;
  final String verificationStatus;

  factory DriverProfile.fromMap(String id, Map<dynamic, dynamic> map) {
    return DriverProfile(
      id: id,
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      carType: CarType.fromValue(map['carType']?.toString() ?? ''),
      carModel: map['carModel']?.toString() ?? '',
      carColor: map['carColor']?.toString() ?? '',
      carNumber: map['carNumber']?.toString() ?? '',
      earnings: _toDouble(map['earnings']),
      verificationStatus: map['verificationStatus']?.toString() ?? 'pending',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'carType': carType.value,
      'carModel': carModel,
      'carColor': carColor,
      'carNumber': carNumber,
      'earnings': earnings,
      'verificationStatus': verificationStatus,
    };
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
