import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/home/home_screen.dart';
import 'package:shop_app/backend/models/order.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_list_screen.dart';
import 'package:shop_app/frontend/user/orders/qr_screen.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.totalPrice,
    required this.cartItems,
    this.clearCartOnSubmit = true,
  });

  final int totalPrice;
  final List<OrderItem> cartItems;
  final bool clearCartOnSubmit;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color primaryBlue = AppColors.primary;
  static const Color primaryGreen = AppColors.secondary;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final authService = AuthService();

  String receiveType = "delivery";
  String? selectedPharmacyId;
  String? selectedPharmacyName;
  String? selectedPharmacyAddress;
  double? selectedPharmacyLat;
  double? selectedPharmacyLng;
  bool loadingUserInfo = true;
  late final List<OrderItem> orderItems;

  int get currentTotalPrice {
    return orderItems.fold(0, (total, item) => total + item.total);
  }

  @override
  void initState() {
    super.initState();
    orderItems = widget.cartItems
        .map(
          (item) => OrderItem(
            medicineId: item.medicineId,
            name: item.name,
            quantity: item.quantity,
            price: item.price,
            supplyPharmacyId: item.supplyPharmacyId,
            supplyPharmacyName: item.supplyPharmacyName,
            supplyStatus: item.supplyStatus,
          ),
        )
        .toList();
    loadUserInfo();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> loadUserInfo() async {
    final user = authService.currentUser;
    if (user == null) {
      if (mounted) setState(() => loadingUserInfo = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();
      final data = doc.data() ?? {};

      if (!mounted) return;
      setState(() {
        nameController.text = (data["name"] ?? user.displayName ?? "")
            .toString();
        phoneController.text = (data["phone"] ?? "").toString();
        addressController.text = (data["address"] ?? "").toString();
        loadingUserInfo = false;
      });
    } catch (_) {
      if (mounted) setState(() => loadingUserInfo = false);
    }
  }

  bool _medicineHasStock(Map<String, dynamic> medData, int quantity) {
    final stockByPharmacy =
        medData["stockByPharmacy"] as Map<String, dynamic>? ?? {};
    if (stockByPharmacy.isNotEmpty) {
      return stockByPharmacy.values.any(
        (value) => (int.tryParse("$value") ?? 0) >= quantity,
      );
    }

    final legacyStock = int.tryParse("${medData["stock"] ?? 0}") ?? 0;
    return legacyStock >= quantity;
  }

  Future<void> submitOrder() async {
    final user = authService.currentUser;
    if (user == null) {
      showMessage("Vui lòng đăng nhập để đặt hàng");
      return;
    }

    if (nameController.text.trim().isEmpty) {
      showMessage("Vui lòng nhập họ tên");
      return;
    }

    if (phoneController.text.trim().isEmpty) {
      showMessage("Vui lòng nhập số điện thoại");
      return;
    }

    if (receiveType == "pickup" && selectedPharmacyId == null) {
      showMessage("Vui lòng chọn chi nhánh nhận thuốc");
      return;
    }

    if (receiveType == "delivery" && selectedPharmacyId == null) {
      showMessage("Vui lòng chọn hiệu thuốc muốn mua");
      return;
    }

    if (receiveType == "delivery" && addressController.text.trim().isEmpty) {
      showMessage("Vui lòng nhập địa chỉ nhận thuốc");
      return;
    }

    final activeOrderItems =
        orderItems.where((item) => item.quantity > 0).toList();
    if (activeOrderItems.isEmpty) {
      showMessage("Vui lòng chọn ít nhất 1 thuốc");
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final medicinesList = <Map<String, dynamic>>[];
      final outOfStockNames = <String>[];

      for (final item in activeOrderItems) {
        var supplyId = "";
        var supplyName = "";
        var supplyStatusValue = "available";

        if (selectedPharmacyId != null) {
          final doc = await FirebaseFirestore.instance
              .collection("medicines")
              .doc(item.medicineId)
              .get();

          if (doc.exists) {
            final medData = doc.data() as Map<String, dynamic>;

            if (!_medicineHasStock(medData, item.quantity)) {
              outOfStockNames.add(item.name);
              continue;
            }

            final medPharmacies = medData["pharmacies"] as List<dynamic>? ?? [];
            final stockByPharmacy =
                medData["stockByPharmacy"] as Map<String, dynamic>? ?? {};
            final selectedStock =
                int.tryParse("${stockByPharmacy[selectedPharmacyId] ?? 0}") ??
                0;

            if (medPharmacies.contains(selectedPharmacyId) &&
                selectedStock >= item.quantity) {
              supplyId = selectedPharmacyId!;
              supplyName = selectedPharmacyName!;
            } else if (medPharmacies.isNotEmpty) {
              final firstPharId = medPharmacies.firstWhere((id) {
                final stock = int.tryParse("${stockByPharmacy[id] ?? 0}") ?? 0;
                return stock >= item.quantity;
              }, orElse: () => medPharmacies.first).toString();
              final pharDoc = await FirebaseFirestore.instance
                  .collection("pharmacies")
                  .doc(firstPharId)
                  .get();
              supplyId = firstPharId;
              supplyName = pharDoc.exists
                  ? ((pharDoc.data() as Map<String, dynamic>)["name"] ??
                        "Nhà thuốc liên kết")
                  : selectedPharmacyName!;
              supplyStatusValue = "pending_transfer";
            } else {
              outOfStockNames.add(item.name);
              continue;
            }
          } else {
            outOfStockNames.add(item.name);
            continue;
          }
        } else {
          supplyId = "";
          supplyName = "";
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

      if (outOfStockNames.isNotEmpty) {
        if (mounted) Navigator.pop(context);
        showMessage(
          "${outOfStockNames.join(', ')} không đủ tồn kho. Vui lòng giảm số lượng hoặc chọn thuốc khác.",
        );
        return;
      }

      if (medicinesList.isEmpty) {
        if (mounted) Navigator.pop(context);
        showMessage("Không thể tạo đơn vì thiếu thuốc trong kho");
        return;
      }
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();
      final storeLat = selectedPharmacyLat ?? 10.7769;
      final storeLng = selectedPharmacyLng ?? 106.7009;
      final orderData = <String, dynamic>{
        "userId": user.uid,
        "userEmail": user.email ?? "",
        "customerName": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "address": receiveType == "pickup"
            ? (selectedPharmacyAddress ?? "")
            : addressController.text.trim(),
        "deliveryAddress": addressController.text.trim(),
        "totalPrice": currentTotalPrice,
        "status": "pending",
        "qrRequired": true,
        "qrScanned": false,
        "createdAt": Timestamp.now(),
        "updatedAt": Timestamp.now(),
        "receiveType": receiveType,
        "fulfillmentPharmacyId": selectedPharmacyId,
        "fulfillmentPharmacyName": selectedPharmacyName,
        "medicines": medicinesList,
      };

      if (receiveType == "pickup") {
        orderData["pickupPharmacyId"] = selectedPharmacyId;
        orderData["pickupPharmacyName"] = selectedPharmacyName;
      } else {
        orderData["deliveryPharmacyId"] = selectedPharmacyId;
        orderData["deliveryPharmacyName"] = selectedPharmacyName;
        orderData["deliveryPharmacyAddress"] = selectedPharmacyAddress;
        orderData["deliveryStatus"] = "waiting_for_pharmacy";
        orderData["deliveryQrScanned"] = false;
        orderData["storeLat"] = storeLat;
        orderData["storeLng"] = storeLng;
        orderData["customerLat"] = storeLat + 0.018;
        orderData["customerLng"] = storeLng + 0.022;
        orderData["courierLat"] = storeLat;
        orderData["courierLng"] = storeLng;
      }

      await FirebaseFirestore.instance
          .collection("orders")
          .doc(orderId)
          .set(orderData);

      if (widget.clearCartOnSubmit) {
        CartService().clear();
      }

      if (!mounted) return;
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => QRScreen(orderId: orderId)),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      showMessage("Lỗi tạo đơn: $e");
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
      (_) => false,
    );
  }

  void increaseQuantity(OrderItem item) {
    setState(() => item.quantity++);
  }

  void decreaseQuantity(OrderItem item) {
    if (item.quantity <= 0) return;
    setState(() => item.quantity--);
  }

  Widget buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      inputFormatters: VietnameseText.inputFormattersFor(
        keyboardType:
            keyboardType ?? (maxLines > 1 ? TextInputType.multiline : null),
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryBlue),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 1.4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        actions: [
          IconButton(
            tooltip: "Về trang chủ",
            onPressed: goHome,
            icon: const Icon(Icons.home_rounded),
          ),
        ],
        title: const Text(
          "Xác nhận đơn",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (loadingUserInfo) ...[
                const LinearProgressIndicator(minHeight: 2),
                const SizedBox(height: 14),
              ],
              const Text(
                "Thông tin người nhận",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                "Thông tin được điền từ hồ sơ, bạn có thể chỉnh sửa trước khi xác nhận.",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 14),
              buildInput(
                controller: nameController,
                label: "Họ và tên",
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 14),
              buildInput(
                controller: phoneController,
                label: "Số điện thoại",
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              if (receiveType == "delivery")
                buildInput(
                  controller: addressController,
                  label: "Địa chỉ nhận thuốc",
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
              if (receiveType == "delivery") ...[
                const SizedBox(height: 14),
                _SelectedPharmacyCard(
                  name: selectedPharmacyName,
                  address: selectedPharmacyAddress,
                  emptyTitle: "Chưa chọn hiệu thuốc",
                  emptySubtitle: "Chọn hiệu thuốc sẽ chuẩn bị và giao đơn",
                  buttonLabel: selectedPharmacyName == null
                      ? "Chọn hiệu thuốc"
                      : "Đổi hiệu thuốc",
                  onSelect: selectPharmacy,
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                "Chọn hình thức nhận thuốc",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _ReceiveOption(
                value: "delivery",
                groupValue: receiveType,
                icon: Icons.local_shipping_outlined,
                title: "Giao hàng tận nơi",
                subtitle: "Nhận thuốc tại địa chỉ của bạn",
                onChanged: (value) => setState(() => receiveType = value),
              ),
              const SizedBox(height: 10),
              _ReceiveOption(
                value: "pickup",
                groupValue: receiveType,
                icon: Icons.storefront_outlined,
                title: "Nhận tại hiệu thuốc",
                subtitle: "Tìm hiệu thuốc Long Châu gần nhất",
                onChanged: (value) => setState(() => receiveType = value),
              ),
              if (receiveType == "pickup") ...[
                const SizedBox(height: 14),
                _SelectedPharmacyCard(
                  name: selectedPharmacyName,
                  address: selectedPharmacyAddress,
                  emptyTitle: "Chưa chọn chi nhánh",
                  emptySubtitle: "Chọn hiệu thuốc nhận đơn gần bạn",
                  buttonLabel: selectedPharmacyName == null
                      ? "Tìm chi nhánh"
                      : "Đổi chi nhánh",
                  onSelect: selectPharmacy,
                ),
              ],
              const SizedBox(height: 20),
              _OrderItemsSection(
                items: orderItems,
                onIncrease: increaseQuantity,
                onDecrease: decreaseQuantity,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: Row(
                  children: [
                    const Text(
                      "Tổng thanh toán",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      CurrencyFormatter.format(currentTotalPrice),
                      style: const TextStyle(
                        color: primaryGreen,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    receiveType == "pickup"
                        ? "Xác nhận và tạo mã QR"
                        : "Đặt đơn và tạo mã QR",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> selectPharmacy() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PharmacyListScreen(isSelectionMode: true),
      ),
    );

    if (result is Map) {
      setState(() {
        selectedPharmacyId = result["id"]?.toString();
        selectedPharmacyName = result["name"]?.toString();
        selectedPharmacyAddress = result["address"]?.toString();
        selectedPharmacyLat = _readNullableDouble(result["lat"]);
        selectedPharmacyLng = _readNullableDouble(result["lng"]);
      });
    }
  }

  double? _readNullableDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse("$value");
  }
}

class _ReceiveOption extends StatelessWidget {
  const _ReceiveOption({
    required this.value,
    required this.groupValue,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final String value;
  final String groupValue;
  final IconData icon;
  final String title;
  final String subtitle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: groupValue == value
                ? const Color(0xFF0052CC)
                : const Color(0xFFE5EAF3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00B050)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              groupValue == value
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: groupValue == value
                  ? const Color(0xFF0052CC)
                  : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderItemsSection extends StatelessWidget {
  const _OrderItemsSection({
    required this.items,
    required this.onIncrease,
    required this.onDecrease,
  });

  final List<OrderItem> items;
  final ValueChanged<OrderItem> onIncrease;
  final ValueChanged<OrderItem> onDecrease;

  @override
  Widget build(BuildContext context) {
    final activeItemCount = items.where((item) => item.quantity > 0).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.medication_liquid_outlined,
                color: Color(0xFF0052CC),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Đơn thuốc",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                "$activeItemCount món",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5EAF3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1F2937),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyFormatter.format(item.price),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyFormatter.format(item.total),
                          style: const TextStyle(
                            color: Color(0xFF00B050),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _QuantityStepper(
                    quantity: item.quantity,
                    onIncrease: () => onIncrease(item),
                    onDecrease: () => onDecrease(item),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E2F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove_rounded,
            enabled: quantity > 0,
            onTap: onDecrease,
          ),
          SizedBox(
            width: 34,
            child: Text(
              "$quantity",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add_rounded,
            enabled: true,
            onTap: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 34,
        height: 38,
        child: Icon(
          icon,
          size: 20,
          color: enabled ? const Color(0xFF0052CC) : Colors.grey.shade300,
        ),
      ),
    );
  }
}

class _SelectedPharmacyCard extends StatelessWidget {
  const _SelectedPharmacyCard({
    required this.name,
    required this.address,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.buttonLabel,
    required this.onSelect,
  });

  final String? name;
  final String? address;
  final String emptyTitle;
  final String emptySubtitle;
  final String buttonLabel;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name ?? emptyTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            address ?? emptySubtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSelect,
              icon: const Icon(Icons.search_rounded),
              label: Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
