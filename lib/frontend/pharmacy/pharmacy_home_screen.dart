import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_notifications_screen.dart';

class PharmacyHomeScreen extends StatefulWidget {
  const PharmacyHomeScreen({super.key});

  @override
  State<PharmacyHomeScreen> createState() => _PharmacyHomeScreenState();
}

class _PharmacyHomeScreenState extends State<PharmacyHomeScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  final AuthService _authService = AuthService();
  final searchController = TextEditingController();
  Timer? _searchDebounce;

  String keyword = "";
  String pharmacyId = "pharmacy_1";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPharmacy();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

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

  Future<void> _loadPharmacy() async {
    final id = await _authService.getPharmacyId();
    if (!mounted) return;
    setState(() {
      pharmacyId = id;
      loading = false;
    });
  }

  int _stockForPharmacy(Map<String, dynamic> data) {
    final stockByPharmacy = data["stockByPharmacy"];
    if (stockByPharmacy is Map && stockByPharmacy[pharmacyId] != null) {
      return int.tryParse(stockByPharmacy[pharmacyId].toString()) ?? 0;
    }
    return int.tryParse((data["stock"] ?? 0).toString()) ?? 0;
  }

  Future<void> createSupplyRequest({
    required String medicineId,
    required String medicineName,
  }) async {
    await FirebaseFirestore.instance.collection("supplyRequests").add({
      "type": "admin_restock",
      "medicineId": medicineId,
      "medicineName": medicineName,
      "pharmacyId": pharmacyId,
      "status": "pending",
      "quantity": 50,
      "createdAt": Timestamp.now(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã gửi yêu cầu cấp thuốc cho admin")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Kho thuốc cửa hàng",
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: primaryGreen,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PharmacyNotificationsScreen(),
                ),
              );
            },
            tooltip: 'Thông báo',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: TextField(
                    controller: searchController,
                    inputFormatters: VietnameseText.inputFormattersFor(),
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: "Tìm thuốc trong kho cửa hàng...",
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: primaryGreen,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF1F3F7),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("medicines")
                        .where("pharmacies", arrayContains: pharmacyId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const _EmptyState(
                          message: "Cửa hàng này chưa có thuốc",
                        );
                      }

                      final medicines = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final name =
                            VietnameseText.normalizeForSearch(data["name"]);
                        return name.contains(keyword);
                      }).toList();

                      if (medicines.isEmpty) {
                        return const _EmptyState(
                          message: "Không tìm thấy thuốc phù hợp",
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                        physics: const BouncingScrollPhysics(),
                        itemCount: medicines.length,
                        itemBuilder: (context, index) {
                          final doc = medicines[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final stock = _stockForPharmacy(data);

                          return _MedicineInventoryCard(
                            name: data["name"] ?? "Thuốc không tên",
                            description: data["description"] ?? "",
                            price: data["price"] ?? 0,
                            stock: stock,
                            onRequestSupply: stock <= 0
                                ? () => createSupplyRequest(
                                    medicineId: doc.id,
                                    medicineName:
                                        data["name"] ?? "Thuốc không tên",
                                  )
                                : null,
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

class _MedicineInventoryCard extends StatelessWidget {
  const _MedicineInventoryCard({
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.onRequestSupply,
  });

  final String name;
  final String description;
  final Object price;
  final int stock;
  final VoidCallback? onRequestSupply;

  @override
  Widget build(BuildContext context) {
    final outOfStock = stock <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFE6F7ED),
            child: Icon(Icons.medication_rounded, color: Color(0xFF00B050)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                    fontSize: 16,
                  ),
                ),
                if (description.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      CurrencyFormatter.format(
                        int.tryParse(price.toString()) ?? 0,
                      ),
                      style: const TextStyle(
                        color: Color(0xFF00B050),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: outOfStock
                            ? Colors.red.withValues(alpha: 0.1)
                            : const Color(0xFFF1F3F7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        outOfStock ? "Hết thuốc" : "Kho: $stock",
                        style: TextStyle(
                          color: outOfStock ? Colors.red : Colors.grey.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (outOfStock) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onRequestSupply,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text("Yêu cầu cấp"),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: TextStyle(
          color: Colors.grey.shade500,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
