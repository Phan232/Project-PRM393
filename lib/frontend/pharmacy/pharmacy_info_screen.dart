import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/services/auth_service.dart';

class PharmacyInfoScreen extends StatefulWidget {
  const PharmacyInfoScreen({super.key});

  @override
  State<PharmacyInfoScreen> createState() => _PharmacyInfoScreenState();
}

class _PharmacyInfoScreenState extends State<PharmacyInfoScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  final AuthService _authService = AuthService();

  String pharmacyId = "";
  bool loading = true;
  Map<String, dynamic>? pharmacy;
  Map<String, dynamic>? account;

  @override
  void initState() {
    super.initState();
    loadInfo();
  }

  Future<void> loadInfo() async {
    final id = await _authService.getPharmacyId();
    final pharmacyDoc = await FirebaseFirestore.instance
        .collection("pharmacies")
        .doc(id)
        .get();

    final user = _authService.currentUser;
    DocumentSnapshot<Map<String, dynamic>>? accountDoc;
    if (user != null) {
      accountDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();
    }

    if (!mounted) return;
    setState(() {
      pharmacyId = id;
      pharmacy = pharmacyDoc.data();
      account = accountDoc?.data();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryGreen,
        centerTitle: true,
        title: const Text(
          "Thông tin cửa hàng",
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 38,
                              backgroundColor: Color(0xFFE6F7ED),
                              child: Icon(
                                Icons.local_pharmacy_rounded,
                                color: primaryGreen,
                                size: 38,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              pharmacy?["name"] ?? account?["name"] ?? pharmacyId,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _InfoLine(label: "Mã cửa hàng", value: pharmacyId),
                      _InfoLine(
                        label: "Địa chỉ",
                        value: pharmacy?["address"] ?? "Chưa cập nhật",
                      ),
                      _InfoLine(
                        label: "SĐT",
                        value: pharmacy?["phone"] ?? "Chưa cập nhật",
                      ),
                      _InfoLine(
                        label: "Giờ mở cửa",
                        value:
                            "${pharmacy?["openTime"] ?? "--"} - ${pharmacy?["closeTime"] ?? "--"}",
                      ),
                      _InfoLine(
                        label: "Email account",
                        value: account?["email"] ??
                            pharmacy?["accountEmail"] ??
                            "Chưa cập nhật",
                      ),
                      _InfoLine(
                        label: "Vai trò",
                        value: account?["role"] ?? "pharmacy",
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
