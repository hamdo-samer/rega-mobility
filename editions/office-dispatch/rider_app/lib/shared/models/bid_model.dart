class BidModel {
  final String driverId;
  final String driverName;
  final double price;
  final String eta; // e.g., "5 mins"
  final DateTime timestamp;

  BidModel({
    required this.driverId,
    required this.driverName,
    required this.price,
    required this.eta,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'driverId': driverId,
      'driverName': driverName,
      'price': price,
      'eta': eta,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BidModel.fromMap(Map<dynamic, dynamic> map) {
    return BidModel(
      driverId: map['driverId'],
      driverName: map['driverName'],
      price: map['price']?.toDouble() ?? 0.0,
      eta: map['eta'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
