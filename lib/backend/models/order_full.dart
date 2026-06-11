import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_app/backend/models/order.dart';

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final int totalPrice;
  final String status; // pending, confirmed, preparing, ready, completed, cancelled
  final String pickupPharmacyId;
  final String pickupPharmacyName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final String paymentMethod; // cod, online
  final bool isPaid;
  final String? estimatedDeliveryTime;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.pickupPharmacyId,
    required this.pickupPharmacyName,
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.paymentMethod = "cod",
    this.isPaid = false,
    this.estimatedDeliveryTime,
  });

  // Compute item count
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  // Compute total items
  int get totalItems => items.length;

  // Check if order is completed
  bool get isCompleted => status == "completed";

  // Check if order is cancelled
  bool get isCancelled => status == "cancelled";

  // Get status label in Vietnamese
  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Chờ xử lý';
      case 'confirmed':
        return 'Đã xác nhận';
      case 'preparing':
        return 'Đang chuẩn bị';
      case 'ready':
        return 'Sẵn sàng';
      case 'completed':
        return 'Hoàn thành';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
      'status': status,
      'pickupPharmacyId': pickupPharmacyId,
      'pickupPharmacyName': pickupPharmacyName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'notes': notes,
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,
      'estimatedDeliveryTime': estimatedDeliveryTime,
    };
  }

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    return Order(
      id: id,
      userId: map['userId'] ?? '',
      items: (map['items'] as List?)
              ?.map((item) => OrderItem.fromMap(item))
              .toList() ??
          [],
      totalPrice: map['totalPrice'] ?? 0,
      status: map['status'] ?? 'pending',
      pickupPharmacyId: map['pickupPharmacyId'] ?? '',
      pickupPharmacyName: map['pickupPharmacyName'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      notes: map['notes'],
      paymentMethod: map['paymentMethod'] ?? 'cod',
      isPaid: map['isPaid'] ?? false,
      estimatedDeliveryTime: map['estimatedDeliveryTime'],
    );
  }
}
