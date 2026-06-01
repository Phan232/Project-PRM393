import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ProcessOrderScreen extends StatefulWidget {
  const ProcessOrderScreen({super.key});

  @override
  State<ProcessOrderScreen> createState() =>
      _ProcessOrderScreenState();
}

class _ProcessOrderScreenState
    extends State<ProcessOrderScreen> {

  bool scanned = false;

  String orderId = "";

  DocumentSnapshot? order;

  Future<void> loadOrder(String id) async {

    final doc = await FirebaseFirestore.instance
        .collection("orders")
        .doc(id)
        .get();

    if (doc.exists) {
      setState(() {
        order = doc;
      });
    } else {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Không tìm thấy đơn hàng",
          ),
        ),
      );
    }
  }

  Future<void> updateStatus(
      String status) async {

    if (order == null) return;

    await FirebaseFirestore.instance
        .collection("orders")
        .doc(order!.id)
        .update({
      "status": status,
    });

    await loadOrder(order!.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          "Đã cập nhật: $status",
        ),
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Quét QR đơn thuốc",
        ),
      ),

      body: Column(
        children: [

          //--------------------------------
          // CAMERA QR
          //--------------------------------

          if (!scanned)

            Expanded(
              flex: 2,

              child: MobileScanner(

                onDetect: (capture) {

                  final barcode =
                      capture.barcodes.first;

                  final code =
                      barcode.rawValue;

                  if (code == null) {
                    return;
                  }

                  setState(() {
                    scanned = true;
                    orderId = code;
                  });

                  loadOrder(code);
                },
              ),
            ),

          //--------------------------------
          // ORDER INFO
          //--------------------------------

          Expanded(
            flex: 3,

            child: order == null

                ? Center(
              child: Text(
                scanned
                    ? "Đang tải đơn..."
                    : "Đưa QR vào camera",
              ),
            )

                : Padding(
              padding:
              const EdgeInsets.all(15),

              child: ListView(
                children: [

                  Text(
                    "Mã đơn: $orderId",
                    style:
                    const TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  Text(
                    "Khách hàng: "
                        "${order!["customerName"]}",
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    "SĐT: "
                        "${order!["phone"]}",
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    "Địa chỉ: "
                        "${order!["address"]}",
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  Container(
                    padding:
                    const EdgeInsets.all(
                        10),

                    decoration:
                    BoxDecoration(
                      color:
                      getStatusColor(
                        order!["status"],
                      ),
                      borderRadius:
                      BorderRadius
                          .circular(
                          12),
                    ),

                    child: Text(
                      "Trạng thái: "
                          "${order!["status"]}",
                      style:
                      const TextStyle(
                        color:
                        Colors.white,
                        fontWeight:
                        FontWeight
                            .bold,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  const Text(
                    "Danh sách thuốc",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  ...(order!["medicines"]
                  as List)
                      .map(
                        (item) =>
                        Card(
                          child:
                          ListTile(
                            title: Text(
                              item["name"],
                            ),

                            subtitle:
                            Text(
                              "SL: ${item["quantity"]}",
                            ),

                            trailing:
                            Text(
                              "${item["price"]} đ",
                            ),
                          ),
                        ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Text(
                    "Tổng tiền: "
                        "${order!["totalPrice"]} đ",

                    style:
                    const TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Colors.green,
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  ElevatedButton(
                    onPressed: () {
                      updateStatus(
                          "preparing");
                    },

                    child: const Text(
                      "Chuẩn bị thuốc",
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      updateStatus(
                          "completed");
                    },

                    child: const Text(
                      "Hoàn thành đơn",
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () {

                      setState(() {
                        scanned =
                        false;
                        order =
                        null;
                        orderId = "";
                      });
                    },

                    child: const Text(
                      "Quét đơn khác",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}