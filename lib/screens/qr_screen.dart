import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QRScreen extends StatelessWidget {
  final String orderId;

  const QRScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mã nhận thuốc"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [

            QrImageView(
              data: orderId,
              size: 250,
            ),

            const SizedBox(height: 20),

            Text(
              "Mã đơn: $orderId",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Đưa mã này cho hiệu thuốc để nhận thuốc",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}