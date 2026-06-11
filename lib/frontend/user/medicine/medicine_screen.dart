import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:shop_app/frontend/user/cart/cart_screen.dart';
import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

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
        title: const Text(
          "Danh sách thuốc",
        ),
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

          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final medicines =
              snapshot.data!.docs;

          return ListView.builder(
            itemCount: medicines.length,

            itemBuilder: (_, index) {

              final doc =
              medicines[index];

              final data =
              doc.data()
              as Map<String, dynamic>;

              return Card(
                margin:
                const EdgeInsets.all(
                  10,
                ),

                child: ListTile(
                  title: Text(
                    data["name"],
                  ),

                  subtitle: Text(
                    data["description"] ??
                        "",
                  ),

                  trailing: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [

                      Text(
                        CurrencyFormatter.format(data["price"] ?? 0),
                      ),

                      ElevatedButton(
                        onPressed: () {

                          CartService
                              .instance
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
                            const SnackBar(
                              content: Text(
                                "Đã thêm vào giỏ",
                              ),
                            ),
                          );
                        },

                        child: const Text(
                          "Mua",
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      bottomNavigationBar:
      Padding(
        padding:
        const EdgeInsets.all(
          10,
        ),

        child: ElevatedButton(
          child: const Text(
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