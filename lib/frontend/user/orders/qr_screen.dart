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

class QRScreen extends StatefulWidget {
  final String orderId;

  const QRScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends State<QRScreen> {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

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
      print("=== START DOWNLOAD QR ===");
      
      // 1. Kiểm tra và yêu cầu quyền
      if (Platform.isAndroid) {
        print("Platform: Android");
        
        // Android 13+ (API 33+) cần READ_MEDIA_IMAGES
        // Android 12 và thấp hơn cần WRITE_EXTERNAL_STORAGE
        PermissionStatus status;
        
        // Thử request photos permission (Android 13+)
        status = await Permission.photos.request();
        print("Photos permission status: $status");
        
        if (!status.isGranted) {
          // Nếu không được cấp, thử storage permission (Android 12-)
          status = await Permission.storage.request();
          print("Storage permission status: $status");
        }
        
        if (!status.isGranted) {
          if (!mounted) return;
          print("Permission DENIED");
          NotificationHelper.warning(
            context,
            "Cần cấp quyền lưu ảnh. Vui lòng vào Cài đặt > Ứng dụng > Shop App > Quyền để cấp quyền.",
          );
          setState(() => _downloading = false);
          return;
        }
        
        print("Permission GRANTED");
      } else {
        // iOS
        print("Platform: iOS");
        bool hasAccess = await Gal.hasAccess();
        print("Gal hasAccess: $hasAccess");
        
        if (!hasAccess) {
          bool requested = await Gal.requestAccess();
          print("Gal requestAccess result: $requested");
          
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
      print("Starting QR conversion...");

      // 2. Chuyển đổi QR thành hình ảnh
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      print("Image created");
      
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      print("ByteData created");

      if (byteData == null) {
        print("ERROR: ByteData is null");
        if (!mounted) return;
        NotificationHelper.error(context, "Không thể xuất dữ liệu hình ảnh");
        setState(() => _downloading = false);
        return;
      }
      
      Uint8List pngBytes = byteData.buffer.asUint8List();
      print("PNG bytes length: ${pngBytes.length}");

      // 3. Lưu vào thư viện ảnh
      print("Saving to gallery...");
      await Gal.putImageBytes(pngBytes, album: "Shop App");
      print("Saved successfully!");

      if (!mounted) return;
      NotificationHelper.success(
        context,
        "Đã lưu mã QR vào thư viện ảnh thành công!",
      );
    } catch (e, stackTrace) {
      print("ERROR: $e");
      print("StackTrace: $stackTrace");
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
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Mã nhận thuốc",
          style: TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Nút Download
          if (_receiveType == "pickup")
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
                      size: 26,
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryGreen.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 64,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Đặt đơn thuốc thành công!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Mã đơn: ${widget.orderId}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),
                
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection("orders")
                      .doc(widget.orderId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final data = snapshot.data?.data() ?? {};
                    final receiveType =
                        (data["receiveType"] ?? "delivery").toString();
                    if (_receiveType != receiveType) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() => _receiveType = receiveType);
                        }
                      });
                    }
                    final pharmacyName = receiveType == "pickup"
                        ? (data["pickupPharmacyName"] ?? "").toString()
                        : (data["fulfillmentPharmacyName"] ??
                                data["pickupPharmacyName"] ??
                                "")
                            .toString();
                    final pharmacyAddress = (data["address"] ?? "").toString();

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5EAF3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: primaryBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.local_pharmacy_rounded,
                              color: primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  receiveType == "pickup"
                                      ? "Nhà thuốc bạn đã chọn"
                                      : "Nhà thuốc xử lý đơn",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  pharmacyName.isEmpty
                                      ? "Đang cập nhật nhà thuốc"
                                      : pharmacyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (pharmacyAddress.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    pharmacyAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),

                // QR Code với border đẹp
                if (_receiveType == "pickup") ...[
                RepaintBoundary(
                  key: _qrKey,
                  child: OrderQrCard(
                    orderId: widget.orderId,
                    receiveType: _receiveType,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Hướng dẫn
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryBlue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: primaryBlue,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Đưa mã này cho hiệu thuốc để nhận thuốc",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                ] else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: primaryGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryGreen.withValues(alpha: 0.24),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_rounded,
                          color: primaryGreen,
                          size: 30,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Đơn giao tận nhà không cần mã QR. Shipper sẽ đến nhà thuốc lấy thuốc và giao tới địa chỉ của bạn.",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderTimelineScreen(
                            orderId: widget.orderId,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.timeline_rounded),
                    label: const Text(
                      "Theo dõi đơn hàng",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                
                // Nút về trang chủ
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => goHome(context),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(
                      "Về trang chủ",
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
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
