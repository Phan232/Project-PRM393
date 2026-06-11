import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:shop_app/frontend/user/cart/cart_screen.dart';
import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/services/cart_service.dart';

class MedicineScreen extends StatelessWidget {
  final List<String> medicineIds;

  const MedicineScreen({
    super.key,
    required this.medicineIds,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh sách thuốc"),
      ),

      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection("medicines")
            .where(
          FieldPath.documentId,
          whereIn: medicineIds,
        )
            .get(),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Không có thuốc"),
            );
          }

          final medicines = snapshot.data!.docs;

          return ListView.builder(
            itemCount: medicines.length,

            itemBuilder: (context, index) {

              final doc = medicines[index];

              final data =
              doc.data()
              as Map<String, dynamic>;

              return Card(
                margin:
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(
                      Icons.medication,
                    ),
                  ),

                  title: Text(
                    data["name"] ?? "",
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        data["description"] ?? "",
                      ),

                      Text(
                        "Tồn kho: ${data["stock"] ?? 0}",
                      ),
                    ],
                  ),

                  trailing: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [

                      Text(
                        "${data["price"]} đ",
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          color:
                          Colors.green,
                        ),
                      ),

                      const SizedBox(
                        height: 5,
                      ),

                      ElevatedButton(
                        onPressed: () {

                          CartService.instance
                              .addItem(
                            CartItem(
                              id: doc.id,
                              name:
                              data["name"],
                              price:
                              data["price"],
                            ),
                          );

                          ScaffoldMessenger.of(
                              context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                "${data["name"]} đã thêm vào giỏ",
                              ),
                            ),
                          );
                        },

                        child:
                        const Text("Mua"),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),

        child: ElevatedButton.icon(
          icon: const Icon(
            Icons.shopping_cart,
          ),

          label: const Text(
            "Xem giỏ hàng",
          ),

          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const CartScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}