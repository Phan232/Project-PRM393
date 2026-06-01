import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../home/home_screen.dart';

class QRScreen extends StatelessWidget {
  final String orderId;

  const QRScreen({
    super.key,
    required this.orderId,
  });

  void goHome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mã nhận thuốc"),
        actions: [
          IconButton(
            tooltip: "Về trang chủ",
            onPressed: () => goHome(context),
            icon: const Icon(Icons.home_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                QrImageView(
                  data: orderId,
                  size: 250,
                ),
                const SizedBox(height: 20),
                Text(
                  "Mã đơn: $orderId",
                  textAlign: TextAlign.center,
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
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => goHome(context),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(
                      "Về trang chủ",
                      style: TextStyle(fontWeight: FontWeight.bold),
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
