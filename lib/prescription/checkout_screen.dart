import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../pharmacy/pharmacy_list_screen.dart';
import '../screens/qr_screen.dart';
import '../models/order.dart';
import '../services/cart_service.dart';

class CheckoutScreen extends StatefulWidget {
  final int totalPrice;
  final List<OrderItem> cartItems;

  const CheckoutScreen({
    super.key,
    required this.totalPrice,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {

  final nameController =
  TextEditingController();

  final phoneController =
  TextEditingController();

  final addressController =
  TextEditingController();

  String receiveType = "delivery";
  
  String? selectedPharmacyId;
  String? selectedPharmacyName;
  String? selectedPharmacyAddress;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> submitOrder() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập họ tên"),
        ),
      );
      return;
    }

    if (phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập số điện thoại"),
        ),
      );
      return;
    }

    if (receiveType == "pickup" && selectedPharmacyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng chọn hiệu nhận nhận thuốc"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (receiveType == "delivery" && addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập địa chỉ nhận thuốc"),
        ),
      );
      return;
    }

    // Hiển thị vòng quay loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      List<Map<String, dynamic>> medicinesList = [];

      for (var item in widget.cartItems) {
        String supplyId = "";
        String supplyName = "";
        String supplyStatusValue = "available";

        if (receiveType == "pickup") {
          // Lấy thông tin thuốc từ Firestore để check chi nhánh có hàng hay không
          var doc = await FirebaseFirestore.instance
              .collection("medicines")
              .doc(item.medicineId)
              .get();

          if (doc.exists) {
            var medData = doc.data() as Map<String, dynamic>;
            List<dynamic> medPharmacies = medData["pharmacies"] ?? [];

            if (medPharmacies.contains(selectedPharmacyId)) {
              // Thuốc có sẵn tại chi nhánh chọn nhận
              supplyId = selectedPharmacyId!;
              supplyName = selectedPharmacyName!;
              supplyStatusValue = "available";
            } else {
              // Chi nhánh nhận không có thuốc này, hệ thống tự động gom đơn từ các điểm thuốc khác
              if (medPharmacies.isNotEmpty) {
                String firstPharId = medPharmacies.first.toString();
                // Truy vấn tên của điểm thuốc cung cấp
                var pharDoc = await FirebaseFirestore.instance
                    .collection("pharmacies")
                    .doc(firstPharId)
                    .get();

                if (pharDoc.exists) {
                  var pharData = pharDoc.data() as Map<String, dynamic>;
                  supplyId = firstPharId;
                  supplyName = pharData["name"] ?? "Nhà thuốc liên kết";
                } else {
                  supplyId = selectedPharmacyId!;
                  supplyName = selectedPharmacyName!;
                }
                supplyStatusValue = "pending_transfer"; // Đang gom đơn từ điểm thuốc khác
              } else {
                supplyId = selectedPharmacyId!;
                supplyName = selectedPharmacyName!;
                supplyStatusValue = "available";
              }
            }
          } else {
            supplyId = selectedPharmacyId!;
            supplyName = selectedPharmacyName!;
            supplyStatusValue = "available";
          }
        } else {
          // Giao tận nơi mặc định lấy từ chi nhánh chính pharmacy_1
          supplyId = "pharmacy_1";
          supplyName = "Long Châu Quận 1";
          supplyStatusValue = "available";
        }

        medicinesList.add({
          "medicineId": item.medicineId,
          "name": item.name,
          "price": item.price,
          "quantity": item.quantity,
          "supplyPharmacyId": supplyId,
          "supplyPharmacyName": supplyName,
          "supplyStatus": supplyStatusValue,
        });
      }

      String orderId = DateTime.now().millisecondsSinceEpoch.toString();

      Map<String, dynamic> orderData = {
        "userId": "demo_user",
        "customerName": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "address": receiveType == "pickup"
            ? (selectedPharmacyAddress ?? "")
            : addressController.text.trim(),
        "totalPrice": widget.totalPrice,
        "status": "pending",
        "createdAt": Timestamp.now(),
        "receiveType": receiveType,
        "medicines": medicinesList,
      };

      if (receiveType == "pickup") {
        orderData["pickupPharmacyId"] = selectedPharmacyId;
        orderData["pickupPharmacyName"] = selectedPharmacyName;
      }

      await FirebaseFirestore.instance
          .collection("orders")
          .doc(orderId)
          .set(orderData);

      CartService.instance.clear();

      if (!mounted) return;
      Navigator.pop(context); // Tắt loading dialog

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QRScreen(
            orderId: orderId,
          ),
        ),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context); // Tắt loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tạo đơn: $e")),
      );
    }
  }

  Widget buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Xác nhận đơn thuốc"),
      ),

      body: SingleChildScrollView(
        padding:
        const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            buildInput(
              controller: nameController,
              label: "Họ và tên",
              icon: Icons.person,
            ),

            const SizedBox(height: 15),

            buildInput(
              controller: phoneController,
              label: "Số điện thoại",
              icon: Icons.phone,
            ),

            const SizedBox(height: 15),

            if (receiveType == "delivery")
              buildInput(
                controller:
                addressController,
                label:
                "Địa chỉ nhận thuốc",
                icon:
                Icons.location_on,
              ),

            if (receiveType == "pickup") ...[
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store_rounded, color: Colors.green.shade600),
                        const SizedBox(width: 8),
                        const Text(
                          "Nhà thuốc nhận thuốc",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (selectedPharmacyId == null)
                      const Text(
                        "Chưa chọn hiệu thuốc nhận. Vui lòng bấm chọn bên dưới.",
                        style: TextStyle(color: Colors.orange, fontSize: 13),
                      )
                    else ...[
                      Text(
                        selectedPharmacyName ?? "",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedPharmacyAddress ?? "",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PharmacyListScreen(
                                isSelectionMode: true,
                              ),
                            ),
                          );
                          if (result != null && result is Map) {
                            setState(() {
                              selectedPharmacyId = result["id"];
                              selectedPharmacyName = result["name"];
                              selectedPharmacyAddress = result["address"];
                            });
                          }
                        },
                        icon: const Icon(Icons.search_rounded),
                        label: Text(
                          selectedPharmacyId == null
                              ? "Tìm & chọn chi nhánh"
                              : "Thay đổi chi nhánh",
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green.shade700,
                          side: BorderSide(color: Colors.green.shade200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 25),

            const Text(
              "Hình thức nhận thuốc",
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: RadioListTile(
                value: "delivery",
                groupValue: receiveType,
                title: const Text(
                  "Giao tận nơi",
                ),
                subtitle: const Text(
                  "Thuốc được giao đến địa chỉ của bạn",
                ),
                onChanged: (value) {
                  setState(() {
                    receiveType =
                        value.toString();
                  });
                },
              ),
            ),

            Card(
              child: RadioListTile(
                value: "pickup",
                groupValue: receiveType,
                title: const Text(
                  "Nhận tại hiệu thuốc",
                ),
                subtitle: const Text(
                  "Đến chi nhánh để nhận thuốc",
                ),
                onChanged: (value) {
                  setState(() {
                    receiveType =
                        value.toString();
                  });
                },
              ),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 3,
              child: Padding(
                padding:
                const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      "Tổng thanh toán",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      "${widget.totalPrice} đ",
                      style:
                      const TextStyle(
                        fontSize: 24,
                        color:
                        Colors.green,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: Icon(
                  receiveType == "pickup"
                      ? Icons.check_circle_outline
                      : Icons.qr_code,
                ),
                label: Text(
                  receiveType == "pickup"
                      ? "Xác nhận đặt đơn"
                      : "Thanh toán QR",
                  style:
                  const TextStyle(
                    fontSize: 18,
                  ),
                ),
                onPressed: submitOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}