import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/cart/cart_screen.dart';
import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class OrderHistoryDetailScreen extends StatelessWidget {
  const OrderHistoryDetailScreen({super.key, required this.orderId});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  final String orderId;

  Color getStatusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "preparing":
      case "ready":
        return primaryBlue;
      case "completed":
        return primaryGreen;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case "pending":
        return "Đang chờ xử lý";
      case "preparing":
        return "Đang chuẩn bị";
      case "ready":
        return "Sẵn sàng nhận";
      case "completed":
        return "Đã hoàn thành";
      case "cancelled":
        return "Đã hủy";
      default:
        return status;
    }
  }

  void buyAgain(BuildContext context, List<dynamic> medicines) {
    for (final item in medicines) {
      final map = Map<String, dynamic>.from(item as Map);
      CartService().addItem(
        CartItem(
          id: map["medicineId"] ?? "",
          name: map["name"] ?? "",
          price: int.tryParse("${map["price"] ?? 0}") ?? 0,
          quantity: int.tryParse("${map["quantity"] ?? 1}") ?? 1,
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Đã thêm đơn cũ vào giỏ hàng"),
        backgroundColor: primaryGreen,
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Chi tiết đơn hàng",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text("Không tìm thấy đơn hàng"),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data["status"] ?? "";
          final medicines = data["medicines"] as List<dynamic>? ?? [];
          final receiveType = data["receiveType"] ?? "delivery";
          final createdAt = data["createdAt"] as Timestamp?;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: getStatusColor(status).withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: getStatusColor(status)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: getStatusColor(status),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getStatusText(status),
                              style: TextStyle(
                                color: getStatusColor(status),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              status == "completed"
                                  ? "Đơn hàng đã được hoàn thành"
                                  : status == "cancelled"
                                      ? "Đơn hàng đã bị hủy"
                                      : "Đơn hàng đang được xử lý",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Thông tin đơn hàng
                _SectionTitle(title: "Thông tin đơn hàng"),
                const SizedBox(height: 10),
                _InfoCard(
                  children: [
                    _InfoLine(
                      label: "Mã đơn",
                      value: "#$orderId",
                    ),
                    _InfoLine(
                      label: "Khách hàng",
                      value: data["customerName"] ?? "",
                    ),
                    _InfoLine(label: "SĐT", value: data["phone"] ?? ""),
                    _InfoLine(
                      label: receiveType == "pickup"
                          ? "Nhận tại"
                          : "Địa chỉ giao",
                      value: data["address"] ?? "",
                    ),
                    if (receiveType == "pickup")
                      _InfoLine(
                        label: "Chi nhánh",
                        value: data["pickupPharmacyName"] ?? "",
                      )
                    else
                      _InfoLine(
                        label: "Nhà thuốc",
                        value: data["fulfillmentPharmacyName"] ??
                            data["pickupPharmacyName"] ??
                            "",
                      ),
                    _InfoLine(
                      label: "Hình thức",
                      value: receiveType == "pickup"
                          ? "Nhận tại hiệu thuốc"
                          : "Giao hàng tận nơi",
                    ),
                    if (createdAt != null)
                      _InfoLine(
                        label: "Thời gian đặt",
                        value: _formatDateTime(createdAt.toDate()),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Danh sách thuốc
                _SectionTitle(title: "Danh sách thuốc"),
                const SizedBox(height: 10),
                ...medicines.map((item) {
                  final map = Map<String, dynamic>.from(item as Map);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5EAF3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.medication_rounded,
                            color: primaryGreen,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                map["name"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Số lượng: ${map["quantity"] ?? 1}",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(map["price"] ?? 0),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),

                // Tổng tiền
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: primaryGreen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: primaryGreen.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Tổng thanh toán",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(data["totalPrice"] ?? 0),
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Nút mua lại
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => buyAgain(context, medicines),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text(
                      "Mua lại đơn này",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return "$hour:$minute - $day/$month/$year";
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1F2937),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF3)),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

