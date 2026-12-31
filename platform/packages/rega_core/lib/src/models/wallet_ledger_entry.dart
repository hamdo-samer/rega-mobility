import 'package:meta/meta.dart';
import '../enums.dart';

@immutable
class WalletLedgerEntry {
  const WalletLedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.direction,
    required this.status,
    this.rideId,
    this.createdAt,
  });

  final String id;
  final String type;
  final double amount;
  final LedgerDirection direction;
  final String status;
  final String? rideId;
  final DateTime? createdAt;

  factory WalletLedgerEntry.fromMap(String id, Map<dynamic, dynamic> map) {
    return WalletLedgerEntry(
      id: id,
      type: map['type']?.toString() ?? '',
      amount: _toDouble(map['amount']),
      direction: map['direction'] == LedgerDirection.debit.value
          ? LedgerDirection.debit
          : LedgerDirection.credit,
      status: map['status']?.toString() ?? '',
      rideId: map['rideId']?.toString(),
      createdAt: _toDateTime(map['createdAt']),
    );
  }
}

DateTime? _toDateTime(Object? value) {
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  return null;
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
