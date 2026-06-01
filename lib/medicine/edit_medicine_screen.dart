import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditMedicineScreen extends StatefulWidget {
  final String medicineId;
  final Map<String, dynamic> medicine;

  const EditMedicineScreen({
    super.key,
    required this.medicineId,
    required this.medicine,
  });

  @override
  State<EditMedicineScreen> createState() =>
      _EditMedicineScreenState();
}

class _EditMedicineScreenState
    extends State<EditMedicineScreen> {

  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController stockController;
  late TextEditingController descController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.medicine["name"] ?? "",
    );

    priceController = TextEditingController(
      text:
      (widget.medicine["price"] ?? 0)
          .toString(),
    );

    stockController = TextEditingController(
      text:
      (widget.medicine["stock"] ?? 0)
          .toString(),
    );

    descController = TextEditingController(
      text:
      widget.medicine["description"] ?? "",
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

      "name": nameController.text,

      "price":
      int.tryParse(
          priceController.text) ??
          0,

      "stock":
      int.tryParse(
          stockController.text) ??
          0,

      "description":
      descController.text,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
        Text("Cập nhật thành công"),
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
      const EdgeInsets.only(bottom: 15),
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
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Sửa thuốc"),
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
              width:
              double.infinity,
              child:
              ElevatedButton(
                onPressed:
                updateMedicine,
                child:
                const Text(
                  "Lưu thay đổi",
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}