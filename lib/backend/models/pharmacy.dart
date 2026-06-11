class Pharmacy {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String image;
  final double distance;
  final String openTime;

  Pharmacy({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.image,
    required this.distance,
    required this.openTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'image': image,
      'distance': distance,
      'openTime': openTime,
    };
  }

  factory Pharmacy.fromMap(String id, Map<String, dynamic> map) {
    return Pharmacy(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      image: map['image'] ?? '',
      distance: (map['distance'] is double)
          ? map['distance']
          : (map['distance'] is int)
              ? (map['distance'] as int).toDouble()
              : double.tryParse(map['distance'].toString()) ?? 0.0,
      openTime: map['openTime'] ?? '',
    );
  }
}