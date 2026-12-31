import 'package:meta/meta.dart';

@immutable
class RiderProfile {
  const RiderProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.walletBalance = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final double walletBalance;

  factory RiderProfile.fromMap(String id, Map<dynamic, dynamic> map) {
    return RiderProfile(
      id: id,
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      walletBalance: _toDouble(map['wallet_balance']),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'wallet_balance': walletBalance,
    };
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
