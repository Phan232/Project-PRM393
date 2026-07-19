import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/models/order.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/widgets/cart_icon_button.dart';
import 'package:shop_app/frontend/user/prescription/checkout_screen.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';

class SuggestMedicineScreen extends StatelessWidget {
  const SuggestMedicineScreen({
    super.key,
    required this.symptom,
    this.symptoms = const [],
  });

  final String symptom;
  final List<String> symptoms;

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  List<String> get selectedSymptoms {
    final values = symptoms.isEmpty ? [symptom] : symptoms;
    return values
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  int medicinePrice(Map<String, dynamic> data) {
    return int.tryParse("${data["price"] ?? 0}") ?? 0;
  }

  int totalPriceOf(List<QueryDocumentSnapshot<Object?>> medicines) {
    return medicines.fold(0, (total, doc) {
      final data = doc.data() as Map<String, dynamic>;
      return total + medicinePrice(data);
    });
  }

  List<OrderItem> buildOrderItems(
    List<QueryDocumentSnapshot<Object?>> medicines,
  ) {
    return medicines.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return OrderItem(
        medicineId: doc.id,
        name: data["name"] ?? "",
        quantity: 1,
        price: medicinePrice(data),
      );
    }).toList();
  }

  void addToCart(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) {
    CartService().addItem(
      CartItem(
        id: id,
        name: data["name"] ?? "",
        price: medicinePrice(data),
      ),
    );
    NotificationHelper.success(
      context,
      "Đã thêm ${data["name"] ?? "thuốc"} vào giỏ hàng",
    );
  }

  void buyNow(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) {
    final price = medicinePrice(data);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          totalPrice: price,
          clearCartOnSubmit: false,
          cartItems: [
            OrderItem(
              medicineId: id,
              name: data["name"] ?? "",
              quantity: 1,
              price: price,
            ),
          ],
        ),
      ),
    );
  }

  void buyAll(
    BuildContext context,
    List<QueryDocumentSnapshot<Object?>> medicines,
  ) {
    final orderItems = buildOrderItems(medicines);
    if (orderItems.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          totalPrice: totalPriceOf(medicines),
          clearCartOnSubmit: false,
          cartItems: orderItems,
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
        title: Text(
          selectedSymptoms.length == 1
              ? "Gợi ý cho: ${selectedSymptoms.first}"
              : "Gợi ý ${selectedSymptoms.length} triệu chứng",
          style: const TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          CartIconButton(),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("medicines").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final symptomFilters = selectedSymptoms.toSet();
          final medicines = (snapshot.data?.docs ?? []).where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final medicineSymptoms = (data["symptoms"] as List<dynamic>? ?? [])
                .map((item) => item.toString())
                .toSet();
            return symptomFilters.any(medicineSymptoms.contains);
          }).toList();
          if (medicines.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "Chưa có thuốc gợi ý phù hợp. Bạn có thể thử triệu chứng khác hoặc xem danh sách thuốc.",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  physics: const BouncingScrollPhysics(),
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
              final doc = medicines[index];
              final data = doc.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: const Color(0xFF0052CC).withValues(alpha: 0.015),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                primaryGreen.withValues(alpha: 0.08),
                                primaryGreen.withValues(alpha: 0.16),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.medication_rounded,
                            color: primaryGreen,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data["name"] ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF1F2937),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                data["description"] ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Giá bán lẻ",
                                style: TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyFormatter.format(data["price"] ?? 0),
                                style: const TextStyle(
                                  color: primaryGreen,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => addToCart(context, doc.id, data),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: primaryBlue.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: primaryBlue.withValues(alpha: 0.15),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_shopping_cart_rounded,
                                    color: primaryBlue,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => buyNow(context, doc.id, data),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        primaryGreen,
                                        Color(0xFF00D166),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryGreen.withValues(alpha: 0.25),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.flash_on_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        "Mua ngay",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
                  },
                ),
              ),
              _BuyAllBar(
                itemCount: medicines.length,
                totalPrice: totalPriceOf(medicines),
                onPressed: () => buyAll(context, medicines),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BuyAllBar extends StatelessWidget {
  const _BuyAllBar({
    required this.itemCount,
    required this.totalPrice,
    required this.onPressed,
  });

  final int itemCount;
  final int totalPrice;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$itemCount thuốc gợi ý",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.format(totalPrice),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SuggestMedicineScreen.primaryGreen,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0052CC),
                    Color(0xFF008CFF),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x330052CC),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onPressed,
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.flash_on_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Mua ngay",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

