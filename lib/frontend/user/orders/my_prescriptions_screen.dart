import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/backend/services/auth_service.dart';

import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/user/orders/edit_order_screen.dart';
import 'package:shop_app/frontend/user/orders/order_timeline_screen.dart';
import 'package:shop_app/frontend/user/orders/prescription_order_detail_screen.dart';

class MyPrescriptionsScreen extends StatelessWidget {
  const MyPrescriptionsScreen({super.key});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  Color getStatusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "preparing":
      case "ready":
      case "delivering":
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
    if (status == "delivering") {
      return "Đang giao hàng";
    }

    switch (status) {
      case "pending":
        return "Đang chờ xử lý";
      case "preparing":
        return "Đang chuẩn bị";
      case "ready":
        return "Sẵn sàng nhận thuốc";
      case "completed":
        return "Đã hoàn thành";
      case "cancelled":
        return "Đã hủy";
      default:
        return status;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "pending":
        return Icons.schedule_rounded;
      case "preparing":
        return Icons.inventory_2_rounded;
      case "ready":
        return Icons.check_circle_outline_rounded;
      case "delivering":
        return Icons.delivery_dining_rounded;
      case "completed":
        return Icons.task_alt_rounded;
      case "cancelled":
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: primaryBlue,
          title: const Text(
            "Đơn thuốc của tôi",
            style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(
          child: Text("Vui lòng đăng nhập để xem đơn thuốc"),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Đơn thuốc của tôi",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("userId", isEqualTo: user.uid)
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    "Lỗi: ${snapshot.error}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyPrescriptionsScreen(),
                        ),
                      );
                    },
                    child: const Text("Thử lại"),
                  ),
                ],
              ),
            );
          }

          final allOrders = snapshot.data?.docs ?? [];
          
          final orders = allOrders.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data["status"] ?? "";
            return ["pending", "preparing", "ready", "delivering"]
                .contains(status);
          }).toList();

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Chưa có đơn thuốc nào",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Các đơn đang xử lý sẽ hiển thị tại đây",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final data = order.data() as Map<String, dynamic>;
              final status = data["status"] ?? "";
              final createdAt = data["createdAt"] as Timestamp?;
              final receiveType = (data["receiveType"] ?? "delivery").toString();
              final pharmacyName = receiveType == "pickup"
                  ? (data["pickupPharmacyName"] ?? "").toString()
                  : (data["fulfillmentPharmacyName"] ??
                          data["pickupPharmacyName"] ??
                          "")
                      .toString();
              final dateStr = createdAt != null
                  ? _formatDate(createdAt.toDate())
                  : "";

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PrescriptionOrderDetailScreen(
                        orderId: order.id,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: getStatusColor(status).withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: getStatusColor(status)
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              getStatusIcon(status),
                              color: getStatusColor(status),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "#${order.id}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(status)
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    getStatusText(status),
                                    style: TextStyle(
                                      color: getStatusColor(status),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (status == "pending")
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                color: primaryBlue,
                                size: 24,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditOrderScreen(
                                      orderId: order.id,
                                    ),
                                  ),
                                );
                              },
                              tooltip: 'Chỉnh sửa đơn',
                            )
                          else
                            IconButton(
                              icon: Icon(
                                Icons.timeline_rounded,
                                color: primaryBlue,
                                size: 26,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderTimelineScreen(
                                      orderId: order.id,
                                    ),
                                  ),
                                );
                              },
                              tooltip: 'Theo dõi tiến độ',
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (pharmacyName.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.local_pharmacy_rounded,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                receiveType == "pickup"
                                    ? "Nhận tại: $pharmacyName"
                                    : "Nhà thuốc xử lý: $pharmacyName",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      Divider(color: Colors.grey.shade200, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                dateStr,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            CurrencyFormatter.format(data["totalPrice"] ?? 0),
                            style: const TextStyle(
                              color: primaryGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return "$hour:$minute - $day/$month/$year";
  }
}
