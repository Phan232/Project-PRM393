import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class AggregationManagementScreen extends StatefulWidget {
  const AggregationManagementScreen({super.key});

  @override
  State<AggregationManagementScreen> createState() =>
      _AggregationManagementScreenState();
}

class _AggregationManagementScreenState
    extends State<AggregationManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthService _authService = AuthService();
  String _myPharmacyId = "pharmacy_1";
  bool _loading = true;

  final Color primaryGreen = const Color(0xFF00B050);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPharmacyId();
  }

  Future<void> _loadPharmacyId() async {
    String pharId = await _authService.getPharmacyId();
    if (mounted) {
      setState(() {
        _myPharmacyId = pharId;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Cập nhật trạng thái gom của một mặt hàng cụ thể trong đơn hàng
  Future<void> _updateMedicineSupplyStatus(
    String orderId,
    String medicineId,
    String newStatus,
  ) async {
    // Lưu messenger trước khi thực hiện async operations
    final messenger = ScaffoldMessenger.of(context);
    
    try {
      DocumentReference orderRef = FirebaseFirestore.instance
          .collection("orders")
          .doc(orderId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(orderRef);
        if (!snapshot.exists) return;

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        List<dynamic> medicines = List.from(data["medicines"] ?? []);

        for (int i = 0; i < medicines.length; i++) {
          Map<String, dynamic> med = Map.from(medicines[i]);
          if (med["medicineId"] == medicineId) {
            med["supplyStatus"] = newStatus;
            medicines[i] = med;
            break;
          }
        }

        transaction.update(orderRef, {"medicines": medicines});
      });

      if (mounted) {
        // Xóa tất cả SnackBar hiện tại trước khi hiển thị cái mới
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text("Đã cập nhật trạng thái thuốc sang: $newStatus"),
            backgroundColor: primaryGreen,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text("Lỗi cập nhật: $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
          ),
        );
      }
    }
  }

  // Cập nhật trạng thái toàn bộ đơn hàng
  Future<void> _sendRequestedMedicine({
    required String requestId,
    required String orderId,
    required String medicineId,
    required int quantity,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final requestRef =
        FirebaseFirestore.instance.collection("supplyRequests").doc(requestId);
    final orderRef =
        FirebaseFirestore.instance.collection("orders").doc(orderId);
    final medicineRef =
        FirebaseFirestore.instance.collection("medicines").doc(medicineId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final orderSnapshot = await transaction.get(orderRef);
        if (!orderSnapshot.exists) return;

        final orderData = orderSnapshot.data() as Map<String, dynamic>;
        final medicines = List<dynamic>.from(orderData["medicines"] ?? []);

        for (var i = 0; i < medicines.length; i++) {
          final med = Map<String, dynamic>.from(medicines[i] as Map);
          if (med["medicineId"] == medicineId &&
              med["supplyRequestId"] == requestId) {
            med["supplyStatus"] = "transferred";
            med["transferredAt"] = Timestamp.now();
            medicines[i] = med;
            break;
          }
        }

        transaction.update(orderRef, {
          "medicines": medicines,
          "updatedAt": Timestamp.now(),
        });
        transaction.update(requestRef, {
          "status": "sent",
          "sentAt": Timestamp.now(),
        });
        transaction.update(medicineRef, {
          "stockByPharmacy.$_myPharmacyId": FieldValue.increment(-quantity),
        });
      });

      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: const Text("Đã gửi thuốc cho chi nhánh yêu cầu"),
          backgroundColor: primaryGreen,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text("Không gửi được thuốc: $e"),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    // Lưu messenger trước khi thực hiện async operations
    final messenger = ScaffoldMessenger.of(context);
    
    await FirebaseFirestore.instance.collection("orders").doc(orderId).update({
      "status": status,
    });

    if (mounted) {
      if (status != "preparing") {
        // Xóa tất cả SnackBar hiện tại trước khi hiển thị cái mới
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text("Trạng thái đơn hàng: $status"),
            backgroundColor: primaryGreen,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
          ),
        );
      }
    }
  }

  // Kiểm tra xem tất cả mặt hàng trong đơn đã sẵn sàng chưa (available hoặc transferred)
  bool _areAllMedicinesReady(List<dynamic> medicines) {
    for (var med in medicines) {
      String status = med["supplyStatus"] ?? "available";
      if (status != "available" && status != "transferred") {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Điều Phối Gom Đơn Liên Chi Nhánh",
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryGreen,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryGreen,
          tabs: const [
            Tab(icon: Icon(Icons.store_rounded), text: "Đơn Nhận Tại Đây"),
            Tab(
              icon: Icon(Icons.local_shipping_rounded),
              text: "Yêu Cầu Cấp Thuốc",
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildMyPickupOrdersTab(), _buildMySupplyRequestsTab()],
      ),
    );
  }

  // ============================================
  // TAB 1: ĐƠN NHẬN TẠI ĐÂY (PICKUP AT THIS STORE)
  // ============================================
  Widget _buildMyPickupOrdersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("orders")
          .where("pickupPharmacyId", isEqualTo: _myPharmacyId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  "Không có đơn hàng nào đăng ký nhận tại quầy này",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        final orders = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data["qrScanned"] == true;
        }).toList();

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  "Chưa có đơn nào được quét QR tại quầy này",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final doc = orders[index];
            final data = doc.data() as Map<String, dynamic>;
            final medicines = data["medicines"] as List<dynamic>? ?? [];
            final orderStatus = data["status"] ?? "pending";
            final bool allReady = _areAllMedicinesReady(medicines);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: allReady
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  child: Icon(
                    allReady ? Icons.check_circle : Icons.hourglass_empty,
                    color: allReady ? Colors.green : Colors.orange,
                  ),
                ),
                title: Text(
                  "Đơn: ${doc.id}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  "Khách hàng: ${data["customerName"] ?? 'N/A'} • ${data["phone"] ?? ''}",
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text(
                              "Trạng thái đơn: ${orderStatus.toUpperCase()}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: orderStatus == "completed"
                                    ? Colors.green
                                    : orderStatus == "preparing"
                                    ? Colors.blue
                                    : Colors.orange,
                              ),
                            ),
                            Text(
                              "Tổng tiền: ${CurrencyFormatter.format(data["totalPrice"] ?? 0)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Danh sách thuốc & Nguồn cung ứng:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...medicines.map((med) {
                          String supplyStatus =
                              med["supplyStatus"] ?? "available";
                          String supplyName = med["supplyPharmacyName"] ?? "";
                          bool isLocal =
                              med["supplyPharmacyId"] == _myPharmacyId;

                          Color statusColor = Colors.green;
                          String statusText = "Sẵn có tại quầy";

                          if (!isLocal) {
                            if (supplyStatus == "pending_transfer") {
                              statusColor = Colors.orange;
                              statusText = "Thiếu - cần gửi yêu cầu cấp thuốc";
                            } else if (supplyStatus == "requested_transfer") {
                              statusColor = Colors.blue;
                              statusText = "Đã gửi yêu cầu tới: $supplyName";
                            } else if (supplyStatus == "transferred") {
                              statusColor = Colors.green;
                              statusText = "Đã gom xong từ: $supplyName";
                            }
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${med["name"]} (SL: ${med["quantity"]})",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isLocal &&
                                    supplyStatus == "sent_transfer")
                                  ElevatedButton(
                                    onPressed: () =>
                                        _updateMedicineSupplyStatus(
                                          doc.id,
                                          med["medicineId"],
                                          "transferred",
                                        ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryGreen,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                    ),
                                    child: const Text("Xác nhận đã nhận"),
                                  ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        // Nút chuyển trạng thái đơn hàng khi đã đủ thuốc
                        if (allReady && orderStatus != "completed")
                          Row(
                            children: [
                              if (orderStatus == "pending")
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _updateOrderStatus(doc.id, "preparing"),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text("Chuẩn bị thuốc"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                    ),
                                  ),
                                ),
                              if (orderStatus == "preparing")
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _updateOrderStatus(doc.id, "completed"),
                                    icon: const Icon(Icons.done_all),
                                    label: const Text("Hoàn thành giao thuốc"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================
  // TAB 2: YÊU CẦU CẤP THUỐC (SUPPLY REQUESTS)
  // ============================================
  Widget _buildMySupplyRequestsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("supplyRequests")
          .where("supplyPharmacyId", isEqualTo: _myPharmacyId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = (snapshot.data?.docs ?? []).where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = (data["status"] ?? "pending").toString();
          return status == "pending" || status == "requested";
        }).toList();

        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.done_all_rounded,
                  size: 64,
                  color: Colors.green.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  "Không có yêu cầu cấp thuốc từ chi nhánh khác",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final doc = requests[index];
            final data = doc.data() as Map<String, dynamic>;
            final quantity = int.tryParse("${data["quantity"] ?? 1}") ?? 1;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.deepOrange.shade50,
                      radius: 22,
                      child: const Icon(Icons.outbox, color: Colors.deepOrange),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${data["medicineName"] ?? "Thuốc"}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Số lượng cần cấp: $quantity",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Gửi đến: ${data["requestingPharmacyName"] ?? data["requestingPharmacyId"] ?? "Chi nhánh yêu cầu"}",
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Đơn hàng: ${data["orderId"] ?? ""}",
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _sendRequestedMedicine(
                        requestId: doc.id,
                        orderId: (data["orderId"] ?? "").toString(),
                        medicineId: (data["medicineId"] ?? "").toString(),
                        quantity: quantity,
                      ),
                      icon: const Icon(Icons.local_shipping, size: 16),
                      label: const Text("Gửi thuốc"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("orders")
          .where("status", isNotEqualTo: "completed")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  "Không có yêu cầu cấp thuốc nào từ chi nhánh khác",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        // Lọc ra các mặt hàng mà chi nhánh này chịu trách nhiệm cấp đi và chưa chuyển
        List<Map<String, dynamic>> transferRequests = [];

        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          if (data["qrScanned"] != true) {
            continue;
          }
          final medicines = data["medicines"] as List<dynamic>? ?? [];
          final pickupPharmacyName =
              data["pickupPharmacyName"] ?? "Chi nhánh nhận";
          final pickupPharmacyId = data["pickupPharmacyId"] ?? "";

          // Chúng ta chỉ cấp hàng nếu không phải điểm nhận của chính mình
          if (pickupPharmacyId != _myPharmacyId) {
            for (var med in medicines) {
              if (med["supplyPharmacyId"] == _myPharmacyId &&
                  med["supplyStatus"] == "pending_transfer") {
                transferRequests.add({
                  "orderId": doc.id,
                  "customerName": data["customerName"] ?? "Khách hàng",
                  "phone": data["phone"] ?? "",
                  "pickupPharmacyName": pickupPharmacyName,
                  "medicineId": med["medicineId"],
                  "name": med["name"],
                  "quantity": med["quantity"],
                });
              }
            }
          }
        }

        if (transferRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.done_all_rounded,
                  size: 64,
                  color: Colors.green.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  "Tuyệt vời! Đã hoàn thành mọi yêu cầu cung ứng",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: transferRequests.length,
          itemBuilder: (context, index) {
            final req = transferRequests[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.deepOrange.shade50,
                      radius: 22,
                      child: const Icon(Icons.outbox, color: Colors.deepOrange),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${req["name"]}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Số lượng: ${req["quantity"]}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Gửi đến: ${req["pickupPharmacyName"]}",
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Thuộc đơn hàng: ${req["orderId"]}",
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _updateMedicineSupplyStatus(
                        req["orderId"],
                        req["medicineId"],
                        "transferred",
                      ),
                      icon: const Icon(Icons.local_shipping, size: 16),
                      label: const Text("Gửi thuốc"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
