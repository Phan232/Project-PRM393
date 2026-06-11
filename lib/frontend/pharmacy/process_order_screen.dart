import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class ProcessOrderScreen extends StatefulWidget {
  const ProcessOrderScreen({super.key});

  @override
  State<ProcessOrderScreen> createState() => _ProcessOrderScreenState();
}

class _ProcessOrderScreenState extends State<ProcessOrderScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  static const Color primaryBlue = Color(0xFF0052CC);

  final AuthService _authService = AuthService();

  bool scanned = false;
  bool loadingPharmacy = true;
  String orderId = "";
  String pharmacyId = "pharmacy_1";
  DocumentSnapshot? order;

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
      loadingPharmacy = false;
    });
  }

  Future<void> loadOrder(String id) async {
    // Lưu messenger trước khi thực hiện async operations
    final messenger = ScaffoldMessenger.of(context);
    
    final doc =
        await FirebaseFirestore.instance.collection("orders").doc(id).get();

    if (!mounted) return;

    if (!doc.exists) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Không tìm thấy đơn hàng"),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
      resetScanner();
      return;
    }

    final data = doc.data() as Map<String, dynamic>;
    final assignedPharmacyId =
        data["pickupPharmacyId"] ?? data["fulfillmentPharmacyId"];

    if (assignedPharmacyId != pharmacyId) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Đơn này không thuộc cửa hàng đang đăng nhập"),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
      resetScanner();
      return;
    }

    if (data["qrScanned"] != true) {
      await FirebaseFirestore.instance.collection("orders").doc(id).update({
        "qrScanned": true,
        "qrScannedAt": Timestamp.now(),
        "updatedAt": Timestamp.now(),
      });
    }

    final updatedDoc =
        await FirebaseFirestore.instance.collection("orders").doc(id).get();

    setState(() {
      orderId = id;
      order = updatedDoc;
    });
  }

  Future<void> updateStatus(String status) async {
    if (order == null) return;

    // Lưu messenger trước khi thực hiện async operations
    final messenger = ScaffoldMessenger.of(context);
    
    final data = order!.data() as Map<String, dynamic>;
    final missing = missingMedicines(data);

    if ((status == "ready" || status == "completed") && missing.isNotEmpty) {
      // Xóa tất cả SnackBar hiện tại trước khi hiển thị cái mới
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Chưa thể hoàn thành vì còn thuốc chưa gom đủ"),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("orders").doc(order!.id).update(
      {"status": status, "updatedAt": Timestamp.now()},
    );

    await loadOrder(order!.id);

    if (!mounted) return;
    if (status != "preparing") {
      // Xóa tất cả SnackBar hiện tại trước khi hiển thị cái mới
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text("Đã chuyển trạng thái: ${statusText(status)}"),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
    }
  }

  Future<void> createSupplyRequests(
    List<Map<String, dynamic>> missing,
  ) async {
    if (missing.isEmpty) return;

    // Lưu messenger trước khi thực hiện async operations
    final messenger = ScaffoldMessenger.of(context);
    
    final batch = FirebaseFirestore.instance.batch();

    for (final item in missing) {
      final requestRef =
          FirebaseFirestore.instance.collection("supplyRequests").doc();
      batch.set(requestRef, {
        "orderId": orderId,
        "medicineId": item["medicineId"],
        "medicineName": item["name"],
        "pharmacyId": pharmacyId,
        "supplyPharmacyId": item["supplyPharmacyId"],
        "supplyPharmacyName": item["supplyPharmacyName"],
        "quantity": item["quantity"] ?? 1,
        "status": "pending",
        "createdAt": Timestamp.now(),
      });
    }

    await batch.commit();

    if (!mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(
        content: Text("Đã tạo yêu cầu cấp thuốc cho admin"),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(top: 60, left: 16, right: 16),
      ),
    );
  }

  List<Map<String, dynamic>> missingMedicines(Map<String, dynamic> data) {
    final medicines = data["medicines"] as List<dynamic>? ?? [];

    return medicines.map((item) => Map<String, dynamic>.from(item)).where(
      (item) {
        final supplyStatus = item["supplyStatus"] ?? "available";
        final supplyPharmacyId = item["supplyPharmacyId"] ?? pharmacyId;
        return supplyStatus == "pending_transfer" ||
            (supplyPharmacyId != pharmacyId && supplyStatus != "transferred");
      },
    ).toList();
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
        return "Đang chuẩn bị thuốc";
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

  String statusDescription(String status) {
    switch (status) {
      case "pending":
        return "Đơn mới được tạo. Hiệu thuốc có thể bắt đầu chuẩn bị thuốc.";
      case "preparing":
      case "processing":
        return "Đơn đang được chuẩn bị. Nếu còn thiếu thuốc, cần chờ chi nhánh cung ứng báo đã gom xong.";
      case "ready":
        return "Thuốc đã chuẩn bị xong và sẵn sàng giao/nhận.";
      case "completed":
        return "Đơn thuốc đã hoàn tất. Không cần xử lý thêm.";
      case "cancelled":
        return "Đơn thuốc đã bị hủy.";
      default:
        return "Trạng thái đơn thuốc hiện tại.";
    }
  }

  void resetScanner() {
    setState(() {
      scanned = false;
      orderId = "";
      order = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = order?.data() as Map<String, dynamic>?;
    final status = data?["status"] ?? "pending";
    final medicines = data?["medicines"] as List<dynamic>? ?? [];
    final missing = data == null ? <Map<String, dynamic>>[] : missingMedicines(data);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: const Color(0xFF1F2937),
        title: const Text("Quét QR đơn thuốc"),
      ),
      body: loadingPharmacy
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (!scanned)
                  Expanded(
                    flex: 3,
                    child: MobileScanner(
                      onDetect: (capture) {
                        final code = capture.barcodes.first.rawValue;
                        if (code == null || scanned) return;

                        setState(() {
                          scanned = true;
                          orderId = code;
                        });
                        loadOrder(code);
                      },
                    ),
                  ),
                Expanded(
                  flex: scanned ? 1 : 2,
                  child: order == null
                      ? Center(
                          child: Text(
                            scanned
                                ? "Đang tải đơn..."
                                : "Đưa mã QR vào khung hình",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _StatusHeader(
                              color: statusColor(status),
                              title: "Trạng thái: ${statusText(status)}",
                              description: statusDescription(status),
                            ),
                            const SizedBox(height: 16),
                            _InfoCard(
                              children: [
                                _InfoLine(label: "Mã đơn", value: orderId),
                                _InfoLine(
                                  label: "Khách hàng",
                                  value: data?["customerName"] ?? "",
                                ),
                                _InfoLine(
                                  label: "SĐT",
                                  value: data?["phone"] ?? "",
                                ),
                                _InfoLine(
                                  label: "Địa chỉ",
                                  value: data?["address"] ?? "",
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            const Text(
                              "Danh sách thuốc",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...medicines.map((item) {
                              return _MedicineOrderTile(
                                item: Map<String, dynamic>.from(item),
                                pharmacyId: pharmacyId,
                              );
                            }),
                            if (missing.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              _MissingMedicinePanel(
                                missing: missing,
                                onCreateRequest: () =>
                                    createSupplyRequests(missing),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Text(
                              "Tổng tiền: ${CurrencyFormatter.format(data?["totalPrice"] ?? 0)}",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 22),
                            if (status == "pending")
                              _ActionButton(
                                label: "Bắt đầu chuẩn bị thuốc",
                                color: primaryBlue,
                                onPressed: () => updateStatus("preparing"),
                              ),
                            if (status == "preparing" ||
                                status == "processing")
                              _ActionButton(
                                label: missing.isEmpty
                                    ? "Đã chuẩn bị xong"
                                    : "Chờ gom đủ thuốc",
                                color: missing.isEmpty
                                    ? Colors.teal
                                    : Colors.grey,
                                onPressed: () => updateStatus("ready"),
                              ),
                            if (status == "ready")
                              _ActionButton(
                                label: missing.isEmpty
                                    ? "Hoàn thành đơn"
                                    : "Chưa thể hoàn thành",
                                color: missing.isEmpty
                                    ? primaryGreen
                                    : Colors.grey,
                                onPressed: () => updateStatus("completed"),
                              ),
                            if (status == "completed")
                              const _CompletedNotice(),
                            const SizedBox(height: 10),
                            _ActionButton(
                              label: "Quét đơn khác",
                              color: Colors.grey,
                              onPressed: resetScanner,
                            ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.color,
    required this.title,
    required this.description,
  });

  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(description, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _MedicineOrderTile extends StatelessWidget {
  const _MedicineOrderTile({
    required this.item,
    required this.pharmacyId,
  });

  final Map<String, dynamic> item;
  final String pharmacyId;

  @override
  Widget build(BuildContext context) {
    final supplyStatus = item["supplyStatus"] ?? "available";
    final supplyPharmacyId = item["supplyPharmacyId"] ?? pharmacyId;
    final isMissing = supplyStatus == "pending_transfer" ||
        (supplyPharmacyId != pharmacyId && supplyStatus != "transferred");

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E0EC)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["name"] ?? "",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text("SL: ${item["quantity"] ?? 0}"),
                if (isMissing) ...[
                  const SizedBox(height: 6),
                  Text(
                    "Thiếu - cần gom từ: ${item["supplyPharmacyName"] ?? "chi nhánh khác"}",
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (supplyStatus == "transferred") ...[
                  const SizedBox(height: 6),
                  const Text(
                    "Đã gom đủ",
                    style: TextStyle(
                      color: _ProcessOrderScreenState.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            CurrencyFormatter.format(item["price"] ?? 0),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MissingMedicinePanel extends StatelessWidget {
  const _MissingMedicinePanel({
    required this.missing,
    required this.onCreateRequest,
  });

  final List<Map<String, dynamic>> missing;
  final VoidCallback onCreateRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Thuốc còn thiếu",
            style: TextStyle(
              color: Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...missing.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                "- ${item["name"]} x ${item["quantity"] ?? 0} từ ${item["supplyPharmacyName"] ?? "chi nhánh khác"}",
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCreateRequest,
              icon: const Icon(Icons.inventory_2_rounded),
              label: const Text("Tạo yêu cầu cấp thuốc"),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _CompletedNotice extends StatelessWidget {
  const _CompletedNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7ED),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        "Đơn này đã hoàn thành và đã được lưu trong lịch sử đơn hàng.",
        style: TextStyle(
          color: Color(0xFF008A3D),
          fontWeight: FontWeight.bold,
        ),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E0EC)),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
