import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:shop_app/frontend/shared/widgets/order_qr_card.dart';
import 'package:shop_app/frontend/user/home/home_screen.dart';
import 'package:shop_app/frontend/user/orders/order_timeline_screen.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_button.dart';

class QRScreen extends StatefulWidget {
  final String orderId;

  const QRScreen({super.key, required this.orderId});

  @override
  State<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends State<QRScreen> {
  static const Color primaryBlue = AppColors.primary;
  static const Color primaryGreen = AppColors.secondary;

  final GlobalKey _qrKey = GlobalKey();
  bool _downloading = false;
  String _receiveType = "delivery";

  void goHome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
      (_) => false,
    );
  }

  Future<void> _downloadQRCode() async {
    if (_downloading) return;

    setState(() => _downloading = true);

    try {
      // 1. Kiểm tra và yêu cầu quyền
      if (Platform.isAndroid) {
        // Android 13+ (API 33+) cần READ_MEDIA_IMAGES
        // Android 12 và thấp hơn cần WRITE_EXTERNAL_STORAGE
        PermissionStatus status;

        status = await Permission.photos.request();

        if (!status.isGranted) {
          status = await Permission.storage.request();
        }

        if (!status.isGranted) {
          if (!mounted) return;
          NotificationHelper.warning(
            context,
            "Cần cấp quyền lưu ảnh. Vui lòng vào Cài đặt > Quyền để cấp quyền.",
          );
          setState(() => _downloading = false);
          return;
        }
      } else {
        // iOS
        bool hasAccess = await Gal.hasAccess();

        if (!hasAccess) {
          bool requested = await Gal.requestAccess();

          if (!requested) {
            if (!mounted) return;
            NotificationHelper.warning(
              context,
              "Cần cấp quyền truy cập ảnh để lưu mã QR",
            );
            setState(() => _downloading = false);
            return;
          }
        }
      }

      if (!mounted) return;

      // 2. Chuyển đổi QR thành hình ảnh
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        if (!mounted) return;
        NotificationHelper.error(context, "Không thể xuất dữ liệu hình ảnh");
        setState(() => _downloading = false);
        return;
      }

      Uint8List pngBytes = byteData.buffer.asUint8List();

      // 3. Lưu vào thư viện ảnh
      await Gal.putImageBytes(pngBytes, album: "Shop App");

      if (!mounted) return;
      NotificationHelper.success(
        context,
        "Đã lưu mã QR vào thư viện ảnh thành công!",
      );
    } catch (e) {
      if (!mounted) return;
      NotificationHelper.error(context, "Lỗi: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _downloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Mã QR đơn thuốc",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
        actions: [
          // Nút Download
          IconButton(
            tooltip: "Tải mã QR",
            onPressed: _downloading ? null : _downloadQRCode,
            icon: _downloading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryBlue,
                    ),
                  )
                : const Icon(
                    Icons.download_rounded,
                    color: primaryBlue,
                    size: 24,
                  ),
          ),
          // Nút Home
          IconButton(
            tooltip: "Về trang chủ",
            onPressed: () => goHome(context),
            icon: const Icon(Icons.home_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                // Success Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGreen.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 28,
                        color: primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Đặt đơn thuốc thành công!",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gray900,
                          ),
                        ),
                        Text(
                          "Hệ thống đã ghi nhận thông tin",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Ticket Container
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Vùng QR Code
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                        child: RepaintBoundary(
                          key: _qrKey,
                          child: OrderQrCard(
                            orderId: widget.orderId,
                            receiveType: _receiveType,
                            compact: true,
                            showInstruction: false,
                          ),
                        ),
                      ),

                      // Nét đứt ngăn cách phong cách vé
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: List.generate(
                            25,
                            (index) => Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                height: 1,
                                color: AppColors.gray200,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Vùng thông tin bên dưới của vé
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Thông tin nhà thuốc
                            StreamBuilder<
                              DocumentSnapshot<Map<String, dynamic>>
                            >(
                              stream: FirebaseFirestore.instance
                                  .collection("orders")
                                  .doc(widget.orderId)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                final data = snapshot.data?.data() ?? {};
                                final receiveType =
                                    (data["receiveType"] ?? "delivery")
                                        .toString();
                                if (_receiveType != receiveType) {
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    if (mounted) {
                                      setState(
                                        () => _receiveType = receiveType,
                                      );
                                    }
                                  });
                                }
                                final pharmacyName = receiveType == "pickup"
                                    ? (data["pickupPharmacyName"] ?? "")
                                          .toString()
                                    : (data["fulfillmentPharmacyName"] ??
                                              data["pickupPharmacyName"] ??
                                              "")
                                          .toString();
                                final pharmacyAddress = (data["address"] ?? "")
                                    .toString();

                                return Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: primaryBlue.withValues(
                                          alpha: 0.08,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.local_pharmacy_rounded,
                                        color: primaryBlue,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            receiveType == "pickup"
                                                ? "Nhà thuốc bạn đã chọn"
                                                : "Nhà thuốc xử lý đơn",
                                            style: const TextStyle(
                                              color: AppColors.gray500,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            pharmacyName.isEmpty
                                                ? "Đang cập nhật nhà thuốc"
                                                : pharmacyName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.gray900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          if (pharmacyAddress.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              pharmacyAddress,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.gray500,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 16),

                            // Hướng dẫn
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    (_receiveType == "pickup"
                                            ? primaryBlue
                                            : primaryGreen)
                                        .withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    _receiveType == "pickup"
                                        ? Icons.info_outline_rounded
                                        : Icons.qr_code_scanner_rounded,
                                    color: _receiveType == "pickup"
                                        ? primaryBlue
                                        : primaryGreen,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _receiveType == "pickup"
                                          ? "Đưa mã này cho hiệu thuốc để nhận thuốc."
                                          : "Giữ mã QR này để shipper quét khi giao thuốc. Đơn chỉ hoàn thành sau khi shipper quét đúng mã.",
                                      style: TextStyle(
                                        color: AppColors.gray700,
                                        fontSize: 11.5,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Hàng nút bấm ngang (Row) giúp tiết kiệm chiều cao và cân đối hơn
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: "Về trang chủ",
                        onPressed: () => goHome(context),
                        height: 50,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: "Theo dõi đơn",
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderTimelineScreen(orderId: widget.orderId),
                            ),
                          );
                        },
                        height: 50,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
