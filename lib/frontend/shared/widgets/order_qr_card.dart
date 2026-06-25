import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class OrderQrCard extends StatelessWidget {
  const OrderQrCard({
    super.key,
    required this.orderId,
    required this.receiveType,
    this.compact = false,
    this.showInstruction = true,
  });

  final String orderId;
  final String receiveType;
  final bool compact;
  final bool showInstruction;

  static const Color primaryBlue = Color(0xFF0052CC);

  @override
  Widget build(BuildContext context) {
    final isPickup = receiveType == 'pickup';
    final instruction = isPickup
        ? 'Đưa mã này cho hiệu thuốc để nhận thuốc'
        : 'Đưa mã này cho shipper quét khi nhận thuốc';
    final outerPadding = compact ? 16.0 : 24.0;
    final qrPadding = compact ? 10.0 : 16.0;
    final qrSize = compact ? 172.0 : 210.0;
    final radius = compact ? 16.0 : 20.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(outerPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, primaryBlue.withValues(alpha: 0.82)],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: compact ? 0.16 : 0.24),
            blurRadius: compact ? 12 : 20,
            offset: Offset(0, compact ? 6 : 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(qrPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(compact ? 14 : 16),
            ),
            child: QrImageView(
              data: orderId,
              size: qrSize,
              backgroundColor: Colors.white,
            ),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(
            isPickup ? 'Mã nhận thuốc' : 'Mã giao thuốc',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: compact ? 4 : 6),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 16,
              vertical: compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '#$orderId',
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          if (showInstruction) ...[
            SizedBox(height: compact ? 8 : 12),
            Text(
              instruction,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: compact ? 12 : 13,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
