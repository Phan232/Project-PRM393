import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/pharmacy/order_detail_screen.dart';
import 'package:shop_app/frontend/pharmacy/process_order_screen.dart';

class PharmacyNotificationsScreen extends StatefulWidget {
  const PharmacyNotificationsScreen({super.key});

  @override
  State<PharmacyNotificationsScreen> createState() =>
      _PharmacyNotificationsScreenState();
}

class _PharmacyNotificationsScreenState
    extends State<PharmacyNotificationsScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  final AuthService _authService = AuthService();
  
  String _pharmacyId = "pharmacy_1";
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPharmacyId();
  }

  Future<void> _loadPharmacyId() async {
    final id = await _authService.getPharmacyId();
    if (!mounted) return;
    setState(() {
      _pharmacyId = id;
      _loading = false;
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "preparing":
      case "ready":
      case "delivering":
        return Colors.blue;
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
        return "Đơn mới chờ xử lý";
      case "preparing":
        return "Đang chuẩn bị thuốc";
      case "ready":
        return "Sẵn sàng giao thuốc";
      case "delivering":
        return "Đang giao thuốc";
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
        return Icons.new_releases_rounded;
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

  String getNotificationMessage(String status, Map<String, dynamic> data) {
    final customerName = data["customerName"] ?? "Khách hàng";
    switch (status) {
      case "pending":
        return "$customerName vừa đặt đơn thuốc mới";
      case "preparing":
        return "Đơn của $customerName đang được chuẩn bị";
      case "ready":
        return "Đơn của $customerName đã sẵn sàng để giao";
      case "delivering":
        return "Shipper đang giao đơn của $customerName";
      case "completed":
        return "Đã hoàn thành giao thuốc cho $customerName";
      default:
        return "Cập nhật đơn hàng";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Thông báo",
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("pickupPharmacyId", isEqualTo: _pharmacyId)
            .orderBy("updatedAt", descending: true)
            .limit(50)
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
                ],
              ),
            );
          }

          final orders = (snapshot.data?.docs ?? []).where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final receiveType = (data["receiveType"] ?? "pickup").toString();
            return receiveType == "delivery" || data["qrScanned"] == true;
          }).toList();

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Chưa có thông báo nào",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Các thông báo về đơn hàng sẽ hiển thị tại đây",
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
              final receiveType = (data["receiveType"] ?? "pickup").toString();
              final updatedAt = data["updatedAt"] as Timestamp?;
              final dateStr = updatedAt != null
                  ? _formatDate(updatedAt.toDate())
                  : "";

              // Kiểm tra nếu đơn vừa cập nhật (trong vòng 1 phút)
              final isNew = updatedAt != null &&
                  DateTime.now().difference(updatedAt.toDate()).inMinutes < 1;

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  final isActive = !["completed", "cancelled"].contains(status);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => isActive
                          ? ProcessOrderScreen(initialOrderId: order.id)
                          : OrderDetailScreen(orderId: order.id),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isNew
                        ? primaryGreen.withValues(alpha: 0.05)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isNew
                          ? primaryGreen.withValues(alpha: 0.3)
                          : getStatusColor(status).withValues(alpha: 0.2),
                      width: isNew ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: getStatusColor(status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          getStatusIcon(status),
                          color: getStatusColor(status),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    getNotificationMessage(status, data),
                                    style: TextStyle(
                                      fontWeight: isNew
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                if (isNew)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      "MỚI",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    getStatusColor(status).withValues(alpha: 0.15),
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
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  receiveType == "delivery"
                                      ? Icons.local_shipping_outlined
                                      : Icons.qr_code_rounded,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  receiveType == "delivery"
                                      ? "Giao tận nhà"
                                      : "Nhận tại quầy",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  CurrencyFormatter.format(
                                      data["totalPrice"] ?? 0),
                                  style: const TextStyle(
                                    color: primaryGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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
