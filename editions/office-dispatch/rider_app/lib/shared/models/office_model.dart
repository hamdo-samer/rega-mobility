class OfficeModel {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  OfficeModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory OfficeModel.fromMap(Map<dynamic, dynamic> map) {
    return OfficeModel(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
    );
  }
}
