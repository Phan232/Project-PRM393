import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/models/order.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';
import 'package:shop_app/frontend/shared/widgets/cart_icon_button.dart';
import 'package:shop_app/frontend/user/prescription/checkout_screen.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key, this.autofocusSearch = false});

  final bool autofocusSearch;

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);
  final searchController = TextEditingController();
  Timer? _searchDebounce;
  String keyword = "";

  void _onSearchChanged(String value) {
    if (VietnameseText.isComposing(searchController.value)) {
      return;
    }
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() => keyword = VietnameseText.normalizeForSearch(value));
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void addToCart(String id, Map<String, dynamic> data) {
    final price = int.tryParse("${data["price"] ?? 0}") ?? 0;
    CartService().addItem(
      CartItem(
        id: id,
        name: data["name"] ?? "",
        price: price,
      ),
    );
    NotificationHelper.success(
      context,
      "Đã thêm ${data["name"] ?? "thuốc"} vào giỏ hàng",
    );
  }

  void buyNow(String id, Map<String, dynamic> data) {
    final price = int.tryParse("${data["price"] ?? 0}") ?? 0;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Danh sách thuốc",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
        actions: const [
          CartIconButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              autofocus: widget.autofocusSearch,
              inputFormatters: VietnameseText.inputFormattersFor(),
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Tìm tên thuốc, công dụng...",
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("medicines")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medicines = (snapshot.data?.docs ?? []).where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final text = [
                    data["name"],
                    data["description"],
                    (data["symptoms"] as List<dynamic>? ?? []).join(" "),
                  ].join(" ");
                  final normalizedText = VietnameseText.normalizeForSearch(text);
                  return normalizedText.contains(keyword);
                }).toList();

                if (medicines.isEmpty) {
                  return const Center(child: Text("Không tìm thấy thuốc"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                                      onTap: () => addToCart(doc.id, data),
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
                                      onTap: () => buyNow(doc.id, data),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
