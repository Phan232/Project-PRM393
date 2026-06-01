import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;

      case "preparing":
        return Colors.blue;

      case "completed":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case "pending":
        return "Đang chờ xử lý";

      case "preparing":
        return "Đang chuẩn bị";

      case "completed":
        return "Đã giao";

      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử đơn thuốc"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .orderBy(
          "createdAt",
          descending: true,
        )
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                "Chưa có đơn hàng nào",
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              final data =
              order.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: getStatusColor(
                      data["status"] ?? "",
                    ),
                    child: const Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    "Đơn ${order.id}",
                  ),
                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        data["customerName"] ?? "",
                      ),
                      Text(
                        getStatusText(
                          data["status"] ?? "",
                        ),
                      ),
                    ],
                  ),
                  trailing: Text(
                    "${data["totalPrice"] ?? 0} đ",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(
                          orderId: order.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(orderId),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data =
          snapshot.data!.data()
          as Map<String, dynamic>;

          final medicines =
          data["medicines"] as List;

          return ListView(
            padding: const EdgeInsets.all(15),
            children: [
              Text(
                "Khách hàng: ${data["customerName"]}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "SĐT: ${data["phone"]}",
              ),

              const SizedBox(height: 10),

              Text(
                "Địa chỉ: ${data["address"]}",
              ),

              const SizedBox(height: 20),

              const Text(
                "Danh sách thuốc",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              ...medicines.map((item) {
                return Card(
                  child: ListTile(
                    title: Text(item["name"]),
                    subtitle: Text(
                      "SL: ${item["quantity"]}",
                    ),
                    trailing: Text(
                      "${item["price"]} đ",
                    ),
                  ),
                );
              }),

              const SizedBox(height: 20),

              Text(
                "Tổng tiền: ${data["totalPrice"]} đ",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}