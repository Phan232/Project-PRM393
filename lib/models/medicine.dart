class Medicine {
  String id;
  String name;
  String description;
  int price;

  Medicine({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
    };
  }

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] is int)
          ? map['price']
          : (map['price'] is double)
              ? (map['price'] as double).toInt()
              : int.tryParse(map['price'].toString()) ?? 0,
    );
  }
}