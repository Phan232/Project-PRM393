import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/auth/login_screen.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  final inventorySearchController = TextEditingController();
  final accountSearchController = TextEditingController();
  String accountRoleFilter = "all";

  @override
  void dispose() {
    inventorySearchController.dispose();
    accountSearchController.dispose();
    super.dispose();
  }

  Future<void> logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> approveSupplyRequest({
    required String requestId,
    required String medicineId,
    required String pharmacyId,
    required int quantity,
  }) async {
    final medicineRef = FirebaseFirestore.instance
        .collection("medicines")
        .doc(medicineId);
    final requestRef = FirebaseFirestore.instance
        .collection("supplyRequests")
        .doc(requestId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(medicineRef);
      if (!snapshot.exists) return;

      transaction.update(medicineRef, {
        "pharmacies": FieldValue.arrayUnion([pharmacyId]),
        "stockByPharmacy.$pharmacyId": FieldValue.increment(quantity),
      });

      transaction.update(requestRef, {
        "status": "approved",
        "approvedAt": Timestamp.now(),
      });
    });
  }

  Future<void> rejectSupplyRequest(String requestId) async {
    await FirebaseFirestore.instance
        .collection("supplyRequests")
        .doc(requestId)
        .update({"status": "rejected", "updatedAt": Timestamp.now()});
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "Admin Long Châu",
            style: TextStyle(
              color: AdminMainScreen.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              tooltip: "Đăng xuất",
              onPressed: logout,
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
            ),
          ],
          bottom: const TabBar(
            labelColor: AdminMainScreen.primaryBlue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AdminMainScreen.primaryBlue,
            tabs: [
              Tab(icon: Icon(Icons.inventory_rounded), text: "Cấp thuốc"),
              Tab(icon: Icon(Icons.medication_rounded), text: "Kho"),
              Tab(icon: Icon(Icons.people_rounded), text: "Account"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SupplyRequestsTab(
              onApprove: approveSupplyRequest,
              onReject: rejectSupplyRequest,
            ),
            _AdminInventoryTab(searchController: inventorySearchController),
            _AccountsTab(
              searchController: accountSearchController,
              roleFilter: accountRoleFilter,
              onRoleFilterChanged: (value) {
                setState(() => accountRoleFilter = value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplyRequestsTab extends StatelessWidget {
  const _SupplyRequestsTab({required this.onApprove, required this.onReject});

  final Future<void> Function({
    required String requestId,
    required String medicineId,
    required String pharmacyId,
    required int quantity,
  })
  onApprove;
  final Future<void> Function(String requestId) onReject;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("supplyRequests")
          .where("status", isEqualTo: "pending")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = (snapshot.data?.docs ?? []).where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data["type"] != "inter_pharmacy_transfer";
        }).toList();
        if (requests.isEmpty) {
          return const Center(child: Text("Không có yêu cầu cấp thuốc"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final doc = requests[index];
            final data = doc.data() as Map<String, dynamic>;
            final quantity = int.tryParse("${data["quantity"] ?? 50}") ?? 50;

            return _AdminCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data["medicineName"] ?? "Thuốc không tên",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text("Cửa hàng: ${data["pharmacyId"] ?? ""}"),
                  Text("Số lượng yêu cầu: $quantity"),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await onApprove(
                              requestId: doc.id,
                              medicineId: data["medicineId"] ?? "",
                              pharmacyId: data["pharmacyId"] ?? "",
                              quantity: quantity,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminMainScreen.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("Duyệt"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onReject(doc.id),
                          child: const Text("Từ chối"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AdminInventoryTab extends StatefulWidget {
  const _AdminInventoryTab({required this.searchController});

  final TextEditingController searchController;

  @override
  State<_AdminInventoryTab> createState() => _AdminInventoryTabState();
}

class _AdminInventoryTabState extends State<_AdminInventoryTab> {
  Timer? _searchDebounce;

  void _refreshSearch(String _) {
    if (VietnameseText.isComposing(widget.searchController.value)) {
      return;
    }
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SearchBox(
          controller: widget.searchController,
          hintText: "Tìm thuốc trong kho...",
          onChanged: _refreshSearch,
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

              final keyword = VietnameseText.normalizeForSearch(
                widget.searchController.text,
              );
              final medicines = (snapshot.data?.docs ?? []).where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final name = VietnameseText.normalizeForSearch(data["name"]);
                final description =
                    VietnameseText.normalizeForSearch(data["description"]);
                return name.contains(keyword) || description.contains(keyword);
              }).toList();

              if (medicines.isEmpty) {
                return const Center(child: Text("Không tìm thấy thuốc"));
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: medicines.length,
                itemBuilder: (context, index) {
                  final data = medicines[index].data() as Map<String, dynamic>;
                  final stockByPharmacy =
                      data["stockByPharmacy"] as Map<String, dynamic>? ?? {};

                  return _AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data["name"] ?? "Thuốc không tên",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: stockByPharmacy.entries.map((entry) {
                            return Chip(
                              label: Text("${entry.key}: ${entry.value}"),
                              backgroundColor: const Color(0xFFE6F7ED),
                            );
                          }).toList(),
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
    );
  }
}

class _AccountsTab extends StatefulWidget {
  const _AccountsTab({
    required this.searchController,
    required this.roleFilter,
    required this.onRoleFilterChanged,
  });

  final TextEditingController searchController;
  final String roleFilter;
  final ValueChanged<String> onRoleFilterChanged;

  @override
  State<_AccountsTab> createState() => _AccountsTabState();
}

class _AccountsTabState extends State<_AccountsTab> {
  Timer? _searchDebounce;

  void _refreshSearch(String _) {
    if (VietnameseText.isComposing(widget.searchController.value)) {
      return;
    }
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: _SearchBox(
                  controller: widget.searchController,
                  hintText: "Tìm account...",
                  onChanged: _refreshSearch,
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 10),
              DropdownButton<String>(
                value: widget.roleFilter,
                items: const [
                  DropdownMenuItem(value: "all", child: Text("Tất cả")),
                  DropdownMenuItem(value: "pharmacy", child: Text("Nhà thuốc")),
                  DropdownMenuItem(value: "shipper", child: Text("Shipper")),
                  DropdownMenuItem(value: "user", child: Text("User")),
                  DropdownMenuItem(value: "admin", child: Text("Admin")),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  widget.onRoleFilterChanged(value);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("users").snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final keyword = VietnameseText.normalizeForSearch(
                widget.searchController.text,
              );
              final users = (snapshot.data?.docs ?? []).where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final role = (data["role"] ?? "").toString();
                final haystack = [
                  data["name"],
                  data["email"],
                  data["role"],
                  data["pharmacyId"],
                ].join(" ");
                final normalizedHaystack =
                    VietnameseText.normalizeForSearch(haystack);

                final matchRole =
                    widget.roleFilter == "all" || role == widget.roleFilter;
                return matchRole && normalizedHaystack.contains(keyword);
              }).toList();

              if (users.isEmpty) {
                return const Center(child: Text("Không tìm thấy account"));
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final data = users[index].data() as Map<String, dynamic>;
                  return _AdminCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor:
                            (data["role"] == "admin"
                                    ? Colors.blue
                                    : data["role"] == "shipper"
                                    ? Colors.deepOrange
                                    : Colors.green)
                                .withValues(alpha: 0.12),
                        child: Icon(
                          data["role"] == "admin"
                              ? Icons.admin_panel_settings_rounded
                              : data["role"] == "pharmacy"
                              ? Icons.storefront_rounded
                              : data["role"] == "shipper"
                              ? Icons.delivery_dining_rounded
                              : Icons.person_rounded,
                        ),
                      ),
                      title: Text(data["name"] ?? ""),
                      subtitle: Text(
                        "${data["email"] ?? ""}\nRole: ${data["role"] ?? ""}"
                        "${data["pharmacyId"] == null ? "" : " • ${data["pharmacyId"]}"}",
                      ),
                      isThreeLine: data["pharmacyId"] != null,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.padding = const EdgeInsets.all(16),
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: TextField(
        controller: controller,
        inputFormatters: VietnameseText.inputFormattersFor(),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}
