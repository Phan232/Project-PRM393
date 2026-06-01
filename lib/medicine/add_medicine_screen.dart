import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() =>
      _AddMedicineScreenState();
}

class _AddMedicineScreenState
    extends State<AddMedicineScreen> {

  final nameController =
  TextEditingController();

  final priceController =
  TextEditingController();

  final stockController =
  TextEditingController();

  final descController =
  TextEditingController();

  Future<void> saveMedicine() async {

    if (nameController.text.isEmpty) {
      return;
    }

    await FirebaseFirestore.instance
        .collection("medicines")
        .add({

      "name": nameController.text,

      "price":
      int.tryParse(
        priceController.text,
      ) ??
          0,

      "stock":
      int.tryParse(
        stockController.text,
      ) ??
          0,

      "description":
      descController.text,

      "categoryId": "cat_1",

      "symptoms": [
        "Cảm cúm"
      ],

      "pharmacies": [
        "pharmacy_1"
      ],
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          "Thêm thuốc thành công",
        ),
      ),
    );

    Navigator.pop(context);
  }

  Widget buildInput(
      String label,
      TextEditingController controller,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 15,
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border:
          const OutlineInputBorder(),
        ),
      ),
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

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Thêm thuốc"),
      ),

      body: Padding(
        padding:
        const EdgeInsets.all(16),
        child: Column(
          children: [

            buildInput(
              "Tên thuốc",
              nameController,
            ),

            buildInput(
              "Giá",
              priceController,
            ),

            buildInput(
              "Tồn kho",
              stockController,
            ),

            buildInput(
              "Mô tả",
              descController,
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                saveMedicine,
                child:
                const Text(
                  "Lưu thuốc",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}