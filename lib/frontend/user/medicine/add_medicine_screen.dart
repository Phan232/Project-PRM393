import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  static const Color primaryGreen = Color(0xFF00B050);

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descController.dispose();
    super.dispose();
  }

  Future<void> saveMedicine() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Vui lòng nhập tên thuốc")));
      return;
    }

    await FirebaseFirestore.instance.collection("medicines").add({
      "name": nameController.text.trim(),
      "price": int.tryParse(priceController.text.trim()) ?? 0,
      "stock": int.tryParse(stockController.text.trim()) ?? 0,
      "description": descController.text.trim(),
      "categoryId": "cat_1",
      "symptoms": ["Cảm cúm"],
      "pharmacies": ["pharmacy_1"],
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Thêm thuốc thành công")));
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
        title: const Text("Thêm thuốc"),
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
                  onPressed: saveMedicine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    "Lưu thuốc",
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
