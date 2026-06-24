import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart'; // Thư viện lưu ảnh mới
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';
import 'package:shop_app/frontend/user/orders/delivery_tracking_screen.dart';
import 'package:shop_app/frontend/user/orders/order_timeline_screen.dart';

class PrescriptionOrderDetailScreen extends StatefulWidget {
  const PrescriptionOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<PrescriptionOrderDetailScreen> createState() =>
      _PrescriptionOrderDetailScreenState();
}

class _PrescriptionOrderDetailScreenState
    extends State<PrescriptionOrderDetailScreen> {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  final GlobalKey _qrKey = GlobalKey();

  Future<void> _saveQrCode() async {
    try {
      // 1. Kiểm tra và yêu cầu cấp quyền truy cập Thư viện ảnh bằng Gal hoặc Permission Handler
      bool hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        // Nếu dùng Android 13 trở lên, ta xin quyền photos, ngược lại xin quyền storage cũ
        if (Platform.isAndroid) {
          final status = await Permission.photos.status;
          if (!status.isGranted) {
            final result = await Permission.photos.request();
            if (!result.isGranted) {
              if (!mounted) return;
              NotificationHelper.warning(
                context,
                "Cần cấp quyền truy cập ảnh để lưu mã QR",
              );
              return;
            }
          }
        } else {
          // Đối với các nền tảng khác, yêu cầu trực tiếp qua hàm requestAccess của Gal
          bool requested = await Gal.requestAccess();
          if (!requested) {
            if (!mounted) return;
            NotificationHelper.warning(
              context,
              "Cần cấp quyền truy cập ảnh để lưu mã QR",
            );
            return;
          }
        }
      }

      if (!mounted) return;
      NotificationHelper.info(context, "Đang xử lý và tải ảnh...");

      // 2. Chuyển đổi Widget mã QR (RepaintBoundary) thành định dạng hình ảnh PNG dạng Bytes
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        if (!mounted) return;
        NotificationHelper.error(context, "Không thể xuất dữ liệu hình ảnh");
        return;
      }
      Uint8List pngBytes = byteData.buffer.asUint8List();

      // 3. Tiến hành lưu mảng Bytes hình ảnh vào Album bằng thư viện Gal thay thế
      await Gal.putImageBytes(pngBytes);

      // Hiển thị thông báo thành công
      if (!mounted) return;
      NotificationHelper.success(
        context,
        "Đã lưu mã QR vào thư viện ảnh thành công!",
      );
    } catch (e) {
      if (!mounted) return;
      NotificationHelper.error(context, "Lỗi khi lưu ảnh: ${e.toString()}");
    }
  }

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
        return "Đang chuẩn bị thuốc";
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

  String getStatusDescription(String status) {
    if (status == "delivering") {
      return "Nhân viên giao hàng đang di chuyển tới địa chỉ nhận thuốc";
    }

    switch (status) {
      case "pending":
        return "Hiệu thuốc đang xác nhận đơn hàng của bạn";
      case "preparing":
        return "Hiệu thuốc đang chuẩn bị thuốc cho bạn";
      case "ready":
        return "Thuốc đã sẵn sàng. Vui lòng đến nhận hoặc chờ giao hàng";
      case "completed":
        return "Đơn hàng đã được hoàn thành";
      case "cancelled":
        return "Đơn hàng đã bị hủy";
      default:
        return "";
    }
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
          "Chi tiết đơn thuốc",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("orders")
            .doc(widget.orderId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text("Không tìm thấy đơn thuốc"),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data["status"] ?? "";
          final medicines = data["medicines"] as List<dynamic>? ?? [];
          final receiveType = (data["receiveType"] ?? "delivery").toString();
          final createdAt = data["createdAt"] as Timestamp?;
          final isPickup = receiveType == "pickup";

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mã QR Card
                if (isPickup) ...[
                RepaintBoundary(
                  key: _qrKey,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryBlue,
                          primaryBlue.withValues(alpha: 0.82),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withValues(alpha: 0.24),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: QrImageView(
                            data: widget.orderId,
                            size: 210,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Mã nhận thuốc",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "#${widget.orderId}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Đưa mã này cho ${receiveType == 'pickup' ? 'hiệu thuốc' : 'nhân viên giao hàng'} để nhận thuốc",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Nút tải QR Code
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveQrCode,
                    icon: const Icon(Icons.download_rounded),
                    label: const Text(
                      "Tải mã QR về máy",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ] else ...[
                  _DeliveryOrderNotice(
                    orderId: widget.orderId,
                    shipperName: (data["shipperName"] ?? "").toString(),
                    deliveryAddress: (data["deliveryAddress"] ??
                            data["address"] ??
                            "")
                        .toString(),
                  ),
                  const SizedBox(height: 20),
                ],

                // Trạng thái Card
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
                          color:
                          getStatusColor(status).withValues(alpha: 0.12),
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
                              getStatusDescription(status),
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

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderTimelineScreen(
                                orderId: widget.orderId,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.timeline_rounded),
                        label: const Text("Xem tiến độ"),
                      ),
                    ),
                    if (receiveType == "delivery") ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DeliveryTrackingScreen(
                                  orderId: widget.orderId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.map_rounded),
                          label: const Text("Bản đồ"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),

                // Thông tin đơn hàng
                _SectionTitle(title: "Thông tin đơn hàng"),
                const SizedBox(height: 10),
                _InfoCard(
                  children: [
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
                          child: const Icon(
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

class _DeliveryOrderNotice extends StatelessWidget {
  const _DeliveryOrderNotice({
    required this.orderId,
    required this.shipperName,
    required this.deliveryAddress,
  });

  final String orderId;
  final String shipperName;
  final String deliveryAddress;

  @override
  Widget build(BuildContext context) {
    final hasShipper = shipperName.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00B050),
            const Color(0xFF0052CC).withValues(alpha: 0.88),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0052CC).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.local_shipping_rounded,
            color: Colors.white,
            size: 42,
          ),
          const SizedBox(height: 14),
          const Text(
            "Đơn giao tận nhà",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasShipper
                ? "Shipper $shipperName sẽ đến nhà thuốc lấy thuốc và giao tới địa chỉ của bạn."
                : "Nhà thuốc sẽ chọn shipper sau khi chuẩn bị xong thuốc. Bạn không cần đưa mã QR cho đơn này.",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.94),
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              deliveryAddress.isEmpty
                  ? "Mã đơn: #$orderId"
                  : "Giao tới: $deliveryAddress",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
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
