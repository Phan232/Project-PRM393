import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/cart/cart_screen.dart';
import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';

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
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() => keyword = value.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void addToCart(String id, Map<String, dynamic> data) {
    CartService().addItem(
      CartItem(
        id: id,
        name: data["name"] ?? "",
        price: int.tryParse("${data["price"] ?? 0}") ?? 0,
      ),
    );
    NotificationHelper.success(
      context,
      "Đã thêm ${data["name"] ?? "thuốc"} vào giỏ hàng",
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
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: const Icon(Icons.shopping_cart_rounded),
              ),
              // Badge số lượng
              Positioned(
                right: 8,
                top: 8,
                child: StreamBuilder<int>(
                  stream: Stream.periodic(
                    const Duration(milliseconds: 100),
                  ).map((_) => CartService().itemCount),
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? CartService().itemCount;
                    if (count == 0) return const SizedBox.shrink();

                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              autofocus: widget.autofocusSearch,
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
                  ].join(" ").toLowerCase();
                  return text.contains(keyword);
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
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5EAF3)),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE6F7ED),
                            child: Icon(
                              Icons.medication_rounded,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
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
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data["description"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  CurrencyFormatter.format(data["price"] ?? 0),
                                  style: const TextStyle(
                                    color: primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: "Thêm vào giỏ",
                            onPressed: () => addToCart(doc.id, data),
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              color: primaryBlue,
                            ),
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
