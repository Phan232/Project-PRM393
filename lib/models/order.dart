class OrderItem {
  String medicineId;
  String name;
  int quantity;
  int price;
  String supplyPharmacyId;
  String supplyPharmacyName;
  String supplyStatus; // 'available', 'pending_transfer', 'transferred'

  OrderItem({
    required this.medicineId,
    required this.name,
    required this.quantity,
    required this.price,
    this.supplyPharmacyId = "",
    this.supplyPharmacyName = "",
    this.supplyStatus = "available",
  });

  int get total => quantity * price;

  Map<String, dynamic> toMap() {
    return {
      "medicineId": medicineId,
      "name": name,
      "quantity": quantity,
      "price": price,
      "supplyPharmacyId": supplyPharmacyId,
      "supplyPharmacyName": supplyPharmacyName,
      "supplyStatus": supplyStatus,
    };
  }

  factory OrderItem.fromMap(
      Map<String, dynamic> map) {
    return OrderItem(
      medicineId: map["medicineId"] ?? "",
      name: map["name"] ?? "",
      quantity: map["quantity"] ?? 0,
      price: map["price"] ?? 0,
      supplyPharmacyId: map["supplyPharmacyId"] ?? "",
      supplyPharmacyName: map["supplyPharmacyName"] ?? "",
      supplyStatus: map["supplyStatus"] ?? "available",
    );
  }
}