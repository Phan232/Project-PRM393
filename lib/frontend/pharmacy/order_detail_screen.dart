import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class OrderDetailScreen extends StatelessWidget {

  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  Future<void> updateStatus(
      String status,
      ) async {

    await FirebaseFirestore.instance
        .collection("orders")
        .doc(orderId)
        .update({
      "status": status,
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Xử lý đơn thuốc",
        ),
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .get(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final data =
          snapshot.data!.data()
          as Map<String, dynamic>;

          return Padding(
            padding:
            const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                Text(
                  "Mã đơn: $orderId",
                ),

                const SizedBox(height: 10),

                Text(
                  "Khách hàng: ${data["customerName"]}",
                ),

                Text(
                  "SĐT: ${data["phone"]}",
                ),

                Text(
                  "Tổng tiền: ${CurrencyFormatter.format(data["totalPrice"] ?? 0)}",
                ),

                const SizedBox(height: 20),

                Text(
                  "Trạng thái: ${data["status"]}",
                  style: const TextStyle(
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {

                      await updateStatus(
                        "processing",
                      );

                      if (!context.mounted)
                        return;

                      Navigator.pop(
                        context,
                      );
                    },

                    child: const Text(
                      "Đang chuẩn bị thuốc",
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {

                      await updateStatus(
                        "ready",
                      );

                      if (!context.mounted)
                        return;

                      Navigator.pop(
                        context,
                      );
                    },

                    child: const Text(
                      "Đã chuẩn bị xong",
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {

                      await updateStatus(
                        "completed",
                      );

                      if (!context.mounted)
                        return;

                      Navigator.pop(
                        context,
                      );
                    },

                    child: const Text(
                      "Đã giao thuốc",
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}