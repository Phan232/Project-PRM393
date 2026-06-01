import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../medicine/add_medicine_screen.dart';
import '../medicine/edit_medicine_screen.dart';

class PharmacyHomeScreen extends StatefulWidget {
  const PharmacyHomeScreen({super.key});

  @override
  State<PharmacyHomeScreen> createState() => _PharmacyHomeScreenState();
}

class _PharmacyHomeScreenState extends State<PharmacyHomeScreen> {
  String keyword = "";
  final Color primaryGreen = const Color(0xFF00B050);

  Future<void> deleteMedicine(String medicineId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Xóa mặt hàng?", style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text("Dữ liệu thuốc này sẽ bị xóa vĩnh viễn khỏi kho hệ thống."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("Hủy bỏ", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, elevation: 0),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Xóa ngay"),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection("medicines").doc(medicineId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Quản lý kho thuốc",
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 28, color: Colors.white),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMedicineScreen()));
        },
      ),
      body: Column(
        children: [
          // Khung tìm kiếm phẳng bo cong hiện đại
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Tìm kiếm tên thuốc trong kho...",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                prefixIcon: Icon(Icons.search_rounded, color: primaryGreen),
                filled: true,
                fillColor: const Color(0xFFF3F4F6),
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              ),
              onChanged: (value) {
                setState(() { keyword = value.toLowerCase(); });
              },
            ),
          ),

          // Stream hiển thị danh sách dược phẩm
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("medicines").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text("Kho thuốc trống", style: TextStyle(color: Colors.grey.shade400)));
                }

                final medicines = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data["name"] ?? "").toString().toLowerCase();
                  return name.contains(keyword);
                }).toList();

                if (medicines.isEmpty) {
                  return Center(child: Text("Không tìm thấy kết quả phù hợp", style: TextStyle(color: Colors.grey.shade500)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: medicines.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (_, index) {
                    final doc = medicines[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6)],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: primaryGreen.withOpacity(0.08),
                          child: Icon(Icons.medication_rounded, color: primaryGreen, size: 24),
                        ),
                        title: Text(
                          data["name"] ?? "Thuốc không tên",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937), fontSize: 15),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (data["description"] != null)
                                Text(data["description"], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text("${data["price"] ?? 0} đ", style: TextStyle(fontWeight: FontWeight.bold, color: primaryGreen, fontSize: 14)),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                                    child: Text("Kho: ${data["stock"] ?? 0}", style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w600)),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_note_rounded, color: Color(0xFF0052CC), size: 26),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditMedicineScreen(medicineId: doc.id, medicine: data),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 22),
                              onPressed: () => deleteMedicine(doc.id),
                            ),
                          ],
                        ),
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