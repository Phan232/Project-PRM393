import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:shop_app/frontend/user/medicine/medicine_screen.dart';

class PrescriptionScreen extends StatelessWidget {
  final String symptom;

  const PrescriptionScreen({
    super.key,
    required this.symptom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(symptom),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("prescriptions")
            .where(
          "symptoms",
          arrayContains: symptom,
        )
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final prescriptions =
              snapshot.data!.docs;

          if (prescriptions.isEmpty) {
            return const Center(
              child: Text(
                "Chưa có đơn thuốc",
              ),
            );
          }

          return ListView.builder(
            itemCount: prescriptions.length,
            itemBuilder: (context, index) {
              final data =
              prescriptions[index].data()
              as Map<String, dynamic>;

              return Card(
                margin:
                const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(
                    data["name"],
                  ),
                  subtitle: Text(
                    "Số thuốc: ${data["medicineIds"].length}",
                  ),
                  trailing:
                  const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MedicineScreen(
                              medicineIds:
                              List<String>.from(
                                data["medicineIds"],
                              ),
                            ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}