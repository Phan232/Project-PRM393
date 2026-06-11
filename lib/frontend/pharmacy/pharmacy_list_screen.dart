import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/pharmacy/pharmacy_detail_screen.dart';

class PharmacyListScreen extends StatelessWidget {
  final bool isSelectionMode;

  const PharmacyListScreen({
    super.key,
    this.isSelectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chọn nhà thuốc"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pharmacies")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final pharmacies =
              snapshot.data!.docs;

          return ListView.builder(
            itemCount: pharmacies.length,

            itemBuilder: (context, index) {

              final data =
              pharmacies[index].data()
              as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.local_pharmacy,
                  ),

                  title: Text(
                    data["name"],
                  ),

                  subtitle: Text(
                    data["address"],
                  ),

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                  ),

                  onTap: () {
                    if (isSelectionMode) {
                      Navigator.pop(context, {
                        "id": pharmacies[index].id,
                        "name": data["name"],
                        "address": data["address"],
                      });
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PharmacyDetailScreen(
                                pharmacyId:
                                pharmacies[index].id,
                              ),
                        ),
                      );
                    }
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