import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';

class EditMedicineScreen extends StatefulWidget {
  const EditMedicineScreen({
    super.key,
    required this.medicineId,
    required this.medicine,
  });

  final String medicineId;
  final Map<String, dynamic> medicine;

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen> {
  static const Color primaryGreen = Color(0xFF00B050);

  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController stockController;
  late final TextEditingController descController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.medicine["name"] ?? "");
    priceController = TextEditingController(
      text: (widget.medicine["price"] ?? 0).toString(),
    );
    stockController = TextEditingController(
      text: (widget.medicine["stock"] ?? 0).toString(),
    );
    descController = TextEditingController(
      text: widget.medicine["description"] ?? "",
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descController.dispose();
    super.dispose();
  }

  Future<void> updateMedicine() async {
    await FirebaseFirestore.instance
        .collection("medicines")
        .doc(widget.medicineId)
        .update({
          "name": nameController.text.trim(),
          "price": int.tryParse(priceController.text.trim()) ?? 0,
          "stock": int.tryParse(stockController.text.trim()) ?? 0,
          "description": descController.text.trim(),
        });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Cập nhật thuốc thành công")));
    Navigator.pop(context);
  }

  Widget buildInput(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        inputFormatters: VietnameseText.inputFormattersFor(
          keyboardType:
              keyboardType ?? (maxLines > 1 ? TextInputType.multiline : null),
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryGreen, width: 1.4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCF6FF),
        elevation: 0,
        foregroundColor: const Color(0xFF1F2937),
        title: const Text("Sửa thuốc"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              buildInput("Tên thuốc", nameController),
              buildInput(
                "Giá",
                priceController,
                keyboardType: TextInputType.number,
              ),
              buildInput(
                "Tồn kho",
                stockController,
                keyboardType: TextInputType.number,
              ),
              buildInput("Mô tả", descController, maxLines: 2),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: updateMedicine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    "Lưu thay đổi",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
