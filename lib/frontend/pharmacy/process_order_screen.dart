import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class ProcessOrderScreen extends StatefulWidget {
  const ProcessOrderScreen({
    super.key,
    this.initialOrderId,
  });

  final String? initialOrderId;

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
  String pharmacyName = "Chi nhánh hiện tại";
  DocumentSnapshot? order;

  @override
  void initState() {
    super.initState();
    _loadPharmacy();
  }

  Future<void> _loadPharmacy() async {
    final id = await _authService.getPharmacyId();
    String name = id;
    try {
      final doc =
          await FirebaseFirestore.instance.collection("pharmacies").doc(id).get();
      final data = doc.data();
      if (data != null) {
        name = (data["name"] ?? id).toString();
      }
    } catch (_) {
      name = id;
    }

    if (!mounted) return;
    setState(() {
      pharmacyId = id;
      pharmacyName = name;
      loadingPharmacy = false;
    });

    final initialOrderId = widget.initialOrderId;
    if (initialOrderId != null && initialOrderId.isNotEmpty) {
      setState(() {
        scanned = true;
        orderId = initialOrderId;
      });
      await loadOrder(initialOrderId);
    }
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

    final receiveType = (data["receiveType"] ?? "pickup").toString();

    if (receiveType == "pickup" && data["qrScanned"] != true) {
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

    final updates = <String, dynamic>{
      "status": status,
      "updatedAt": Timestamp.now(),
    };

    if (status == "delivering") {
      updates["deliveryStatus"] = "on_the_way";
      updates["courierLat"] = 10.7899;
      updates["courierLng"] = 106.7149;
      updates["startedDeliveryAt"] = Timestamp.now();
    }

    if (status == "completed") {
      updates["deliveryStatus"] = "delivered";
      updates["courierLat"] = data["customerLat"] ?? 10.7949;
      updates["courierLng"] = data["customerLng"] ?? 106.7229;
      updates["completedAt"] = Timestamp.now();
    }

    await FirebaseFirestore.instance
        .collection("orders")
        .doc(order!.id)
        .update(updates);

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

  Future<List<_SupplyPharmacyOption>> _loadSupplyOptions(
    Map<String, dynamic> item,
  ) async {
    final medicineId = (item["medicineId"] ?? "").toString();
    final neededQuantity = int.tryParse("${item["quantity"] ?? 1}") ?? 1;
    if (medicineId.isEmpty) return [];

    final medicineDoc = await FirebaseFirestore.instance
        .collection("medicines")
        .doc(medicineId)
        .get();
    final medicineData = medicineDoc.data() ?? {};
    final stockByPharmacy =
        medicineData["stockByPharmacy"] as Map<String, dynamic>? ?? {};
    final pharmacyIds = medicineData["pharmacies"] as List<dynamic>? ?? [];
    final candidates = <String, int>{};

    if (stockByPharmacy.isNotEmpty) {
      stockByPharmacy.forEach((id, stockValue) {
        final stock = int.tryParse("$stockValue") ?? 0;
        if (id != pharmacyId && stock >= neededQuantity) {
          candidates[id] = stock;
        }
      });
    } else {
      for (final idValue in pharmacyIds) {
        final id = idValue.toString();
        if (id != pharmacyId) {
          candidates[id] = neededQuantity;
        }
      }
    }

    final options = <_SupplyPharmacyOption>[];
    for (final entry in candidates.entries) {
      final pharmacyDoc = await FirebaseFirestore.instance
          .collection("pharmacies")
          .doc(entry.key)
          .get();
      final data = pharmacyDoc.data() ?? {};
      options.add(
        _SupplyPharmacyOption(
          id: entry.key,
          name: (data["name"] ?? entry.key).toString(),
          address: (data["address"] ?? "").toString(),
          distance: double.tryParse("${data["distance"] ?? 999}") ?? 999,
          stock: entry.value,
        ),
      );
    }

    options.sort((a, b) => a.distance.compareTo(b.distance));
    return options.take(3).toList();
  }

  Future<void> _requestMedicineSupply(
    Map<String, dynamic> item,
    _SupplyPharmacyOption option,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final requestRef =
        FirebaseFirestore.instance.collection("supplyRequests").doc();
    final orderRef =
        FirebaseFirestore.instance.collection("orders").doc(orderId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final orderSnapshot = await transaction.get(orderRef);
        if (!orderSnapshot.exists) return;

        final orderData = orderSnapshot.data() as Map<String, dynamic>;
        final medicines = List<dynamic>.from(orderData["medicines"] ?? []);
        final medicineId = (item["medicineId"] ?? "").toString();
        final quantity = int.tryParse("${item["quantity"] ?? 1}") ?? 1;

        for (var i = 0; i < medicines.length; i++) {
          final medicine = Map<String, dynamic>.from(medicines[i] as Map);
          if (medicine["medicineId"] == medicineId) {
            medicine["supplyPharmacyId"] = option.id;
            medicine["supplyPharmacyName"] = option.name;
            medicine["supplyStatus"] = "requested_transfer";
            medicine["supplyRequestId"] = requestRef.id;
            medicines[i] = medicine;
            break;
          }
        }

        transaction.update(orderRef, {
          "medicines": medicines,
          "updatedAt": Timestamp.now(),
        });

        transaction.set(requestRef, {
          "type": "inter_pharmacy_transfer",
          "orderId": orderId,
          "medicineId": medicineId,
          "medicineName": item["name"] ?? "",
          "quantity": quantity,
          "requestingPharmacyId": pharmacyId,
          "requestingPharmacyName": pharmacyName,
          "pharmacyId": pharmacyId,
          "supplyPharmacyId": option.id,
          "supplyPharmacyName": option.name,
          "supplyPharmacyAddress": option.address,
          "status": "pending",
          "createdAt": Timestamp.now(),
        });
      });

      await loadOrder(orderId);
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text("Đã gửi yêu cầu cấp ${item["name"]} tới ${option.name}"),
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
          content: Text("Không gửi được yêu cầu cấp thuốc: $e"),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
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

  Future<void> _assignShipper(String shipperId, String shipperName) async {
    if (order == null) return;

    final messenger = ScaffoldMessenger.of(context);

    try {
      await FirebaseFirestore.instance.collection("orders").doc(order!.id).update({
        "shipperId": shipperId,
        "shipperName": shipperName,
        "deliveryStatus": "assigned_to_shipper",
        "assignedShipperAt": Timestamp.now(),
        "updatedAt": Timestamp.now(),
      });

      await loadOrder(order!.id);
      if (!mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text("Đã gán đơn cho shipper $shipperName"),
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
          content: Text("Không gán được shipper: $e"),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(top: 60, left: 16, right: 16),
        ),
      );
    }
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
      case "delivering":
        return Colors.deepPurple;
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
      case "delivering":
        return "Đang giao hàng";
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
      case "delivering":
        return "Nhân viên giao hàng đang di chuyển tới địa chỉ nhận thuốc.";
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
    final receiveType = data?["receiveType"] ?? "pickup";
    final medicines = data?["medicines"] as List<dynamic>? ?? [];
    final missing = data == null ? <Map<String, dynamic>>[] : missingMedicines(data);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF7FF),
        elevation: 0,
        foregroundColor: const Color(0xFF1F2937),
        title: Text(widget.initialOrderId == null
            ? "Quét QR đơn thuốc"
            : "Xử lý đơn thuốc"),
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
                                pharmacyId: pharmacyId,
                                loadSupplyOptions: _loadSupplyOptions,
                                onRequestSupply: _requestMedicineSupply,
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
                             if (status == "ready" &&
                                 receiveType == "delivery" &&
                                 missing.isEmpty) ...[
                               _AssignShipperPanel(
                                 orderData: data ?? {},
                                 onAssign: _assignShipper,
                               ),
                               const _WaitingForShipperHint(),
                             ],
                            if (status == "ready" &&
                                receiveType != "delivery")
                              _ActionButton(
                                label: missing.isEmpty
                                    ? "Hoàn thành đơn"
                                    : "Chưa thể hoàn thành",
                                color: missing.isEmpty
                                    ? primaryGreen
                                    : Colors.grey,
                                onPressed: () => updateStatus("completed"),
                              ),
                             if (status == "delivering")
                               const _DeliveryConfirmationHint(),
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
    final supplyPharmacyName =
        (item["supplyPharmacyName"] ?? "chi nhánh khác").toString();
    final isMissing = supplyStatus == "pending_transfer" ||
        supplyStatus == "requested_transfer" ||
        (supplyPharmacyId != pharmacyId && supplyStatus != "transferred");
    final missingText = supplyStatus == "requested_transfer"
        ? "Đã gửi yêu cầu tới: $supplyPharmacyName"
        : "Thiếu - cần chọn chi nhánh còn thuốc";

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
                    missingText,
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
    required this.pharmacyId,
    required this.loadSupplyOptions,
    required this.onRequestSupply,
  });

  final List<Map<String, dynamic>> missing;
  final String pharmacyId;
  final Future<List<_SupplyPharmacyOption>> Function(Map<String, dynamic> item)
      loadSupplyOptions;
  final Future<void> Function(
    Map<String, dynamic> item,
    _SupplyPharmacyOption option,
  ) onRequestSupply;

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
          const SizedBox(height: 4),
          Text(
            "Chi nhánh cung ứng chỉ được gửi thuốc sau khi bạn gửi yêu cầu.",
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const SizedBox(height: 8),
          ...missing.map(
            (item) => _MissingMedicineRequestCard(
              item: item,
              loadSupplyOptions: loadSupplyOptions,
              onRequestSupply: onRequestSupply,
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingMedicineRequestCard extends StatelessWidget {
  const _MissingMedicineRequestCard({
    required this.item,
    required this.loadSupplyOptions,
    required this.onRequestSupply,
  });

  final Map<String, dynamic> item;
  final Future<List<_SupplyPharmacyOption>> Function(Map<String, dynamic> item)
      loadSupplyOptions;
  final Future<void> Function(
    Map<String, dynamic> item,
    _SupplyPharmacyOption option,
  ) onRequestSupply;

  @override
  Widget build(BuildContext context) {
    final supplyStatus = (item["supplyStatus"] ?? "").toString();
    final supplyName = (item["supplyPharmacyName"] ?? "").toString();
    final requestAlreadySent = supplyStatus == "requested_transfer";

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medication_rounded, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "${item["name"] ?? "Thuốc"} x ${item["quantity"] ?? 1}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (requestAlreadySent)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "Đã gửi yêu cầu tới ${supplyName.isEmpty ? "chi nhánh cung ứng" : supplyName}. Đang chờ chi nhánh đó gửi thuốc.",
                style: const TextStyle(
                  color: _ProcessOrderScreenState.primaryBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            )
          else
            FutureBuilder<List<_SupplyPharmacyOption>>(
              future: loadSupplyOptions(item),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: LinearProgressIndicator(minHeight: 2),
                  );
                }

                final options = snapshot.data ?? [];
                if (options.isEmpty) {
                  return Text(
                    "Chưa tìm thấy chi nhánh khác còn đủ thuốc này.",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  );
                }

                return Column(
                  children: options.map((option) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5EAF3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_rounded,
                            color: _ProcessOrderScreenState.primaryGreen,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Còn ${option.stock} • ${option.distanceText}",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                if (option.address.isNotEmpty)
                                  Text(
                                    option.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => onRequestSupply(item, option),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  _ProcessOrderScreenState.primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            child: const Text("Gửi yêu cầu"),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SupplyPharmacyOption {
  const _SupplyPharmacyOption({
    required this.id,
    required this.name,
    required this.address,
    required this.distance,
    required this.stock,
  });

  final String id;
  final String name;
  final String address;
  final double distance;
  final int stock;

  String get distanceText {
    if (distance >= 999) return "chưa có khoảng cách";
    return "${distance.toStringAsFixed(1)} km";
  }
}

class _AssignShipperPanel extends StatelessWidget {
  const _AssignShipperPanel({
    required this.orderData,
    required this.onAssign,
  });

  final Map<String, dynamic> orderData;
  final Future<void> Function(String shipperId, String shipperName) onAssign;

  @override
  Widget build(BuildContext context) {
    final assignedShipperId = (orderData["shipperId"] ?? "").toString();
    final assignedShipperName = (orderData["shipperName"] ?? "").toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E0EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.badge_rounded, color: Colors.deepPurple),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Chỉ định shipper giao đơn",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      assignedShipperName.isEmpty
                          ? "Chọn shipper trước khi shipper nhận đơn và cập nhật GPS."
                          : "Đang gán cho: $assignedShipperName",
                      style: TextStyle(
                        color: assignedShipperName.isEmpty
                            ? Colors.grey.shade600
                            : Colors.deepPurple,
                        fontWeight: assignedShipperName.isEmpty
                            ? FontWeight.w600
                            : FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("users")
                .where("role", isEqualTo: "shipper")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(minHeight: 4),
                );
              }

              if (snapshot.hasError) {
                return Text(
                  "Không tải được danh sách shipper: ${snapshot.error}",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }

              final shippers = (snapshot.data?.docs ?? []).toList()
                ..sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aName = (aData["name"] ?? aData["email"] ?? "")
                      .toString()
                      .toLowerCase();
                  final bName = (bData["name"] ?? bData["email"] ?? "")
                      .toString()
                      .toLowerCase();
                  return aName.compareTo(bName);
                });

              if (shippers.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Text(
                    "Chưa có tài khoản shipper. Hãy tạo tài khoản role Shipper để gán đơn giao thuốc.",
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                );
              }

              return Column(
                children: shippers.map((doc) {
                  final userData = doc.data() as Map<String, dynamic>;
                  final name = (userData["name"] ??
                          userData["fullName"] ??
                          userData["email"] ??
                          "Shipper")
                      .toString();
                  final email = (userData["email"] ?? "").toString();
                  final phone = (userData["phone"] ?? "").toString();
                  final isAssigned = assignedShipperId == doc.id;
                  final subtitle = [
                    if (email.isNotEmpty) email,
                    if (phone.isNotEmpty) phone,
                  ].join(" • ");

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isAssigned
                          ? Colors.deepPurple.withValues(alpha: 0.08)
                          : const Color(0xFFF8F9FB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isAssigned
                            ? Colors.deepPurple.withValues(alpha: 0.35)
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isAssigned
                              ? Colors.deepPurple
                              : Colors.grey.shade300,
                          foregroundColor:
                              isAssigned ? Colors.white : Colors.grey.shade800,
                          child: Text(
                            name.trim().isEmpty
                                ? "S"
                                : name.trim()[0].toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              if (subtitle.isNotEmpty)
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: isAssigned
                              ? null
                              : () {
                                  onAssign(doc.id, name);
                                },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.deepPurple,
                            side: BorderSide(
                              color: isAssigned
                                  ? Colors.deepPurple.withValues(alpha: 0.25)
                                  : Colors.deepPurple,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: Text(isAssigned ? "Đã gán" : "Gán"),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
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

class _DeliveryConfirmationHint extends StatelessWidget {
  const _DeliveryConfirmationHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.delivery_dining_rounded, color: Colors.deepPurple),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Shipper đang giao thuốc tới khách. Trạng thái hoàn thành sẽ do shipper cập nhật sau khi bàn giao tại địa chỉ nhận.",
              style: TextStyle(
                color: Colors.deepPurple,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaitingForShipperHint extends StatelessWidget {
  const _WaitingForShipperHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.delivery_dining_rounded, color: Colors.deepPurple),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Đơn đã sẵn sàng giao. Shipper sẽ đăng nhập, nhận đơn này và cập nhật GPS thật trong quá trình giao hàng.",
              style: TextStyle(
                color: Colors.deepPurple,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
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
