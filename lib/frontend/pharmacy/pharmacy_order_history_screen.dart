import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class PharmacyOrderHistoryScreen extends StatefulWidget {
  const PharmacyOrderHistoryScreen({super.key});

  @override
  State<PharmacyOrderHistoryScreen> createState() =>
      _PharmacyOrderHistoryScreenState();
}

class _PharmacyOrderHistoryScreenState
    extends State<PharmacyOrderHistoryScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  static const Color primaryBlue = Color(0xFF0052CC);
  final AuthService _authService = AuthService();

  String pharmacyId = "pharmacy_1";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPharmacy();
  }

  Future<void> _loadPharmacy() async {
    final id = await _authService.getPharmacyId();
    if (!mounted) return;
    setState(() {
      pharmacyId = id;
      loading = false;
    });
  }

  Color statusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "preparing":
      case "processing":
        return primaryBlue;
      case "ready":
        return Colors.teal;
      case "completed":
        return primaryGreen;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String statusText(String status) {
    switch (status) {
      case "pending":
        return "Chờ xử lý";
      case "preparing":
      case "processing":
        return "Đang chuẩn bị";
      case "ready":
        return "Đã chuẩn bị xong";
      case "completed":
        return "Đã hoàn thành";
      case "cancelled":
        return "Đã hủy";
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryGreen,
        centerTitle: true,
        title: const Text(
          "Lịch sử đơn hàng",
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: loading
            ? const Stream<QuerySnapshot>.empty()
            : FirebaseFirestore.instance
                  .collection("orders")
                  .where("fulfillmentPharmacyId", isEqualTo: pharmacyId)
                  .snapshots(),
        builder: (context, snapshot) {
          if (loading || snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Chưa có đơn hàng nào"));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data() as Map<String, dynamic>;
              final status = data["status"] ?? "pending";
              final medicines = data["medicines"] as List<dynamic>? ?? [];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: statusColor(
                            status,
                          ).withValues(alpha: 0.12),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            color: statusColor(status),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Đơn: ${doc.id}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${data["customerName"] ?? "Khách hàng"} • ${data["phone"] ?? ""}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          CurrencyFormatter.format(data["totalPrice"] ?? 0),
                          style: const TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatusChip(
                          text: statusText(status),
                          color: statusColor(status),
                        ),
                        _StatusChip(
                          text: "${medicines.length} thuốc",
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      medicines.map((item) => item["name"]).join(", "),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
