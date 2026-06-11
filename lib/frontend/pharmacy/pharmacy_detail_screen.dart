import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:shop_app/frontend/user/orders/qr_screen.dart';

class PharmacyDetailScreen extends StatelessWidget {

  final String pharmacyId;

  const PharmacyDetailScreen({
    super.key,
    required this.pharmacyId,
  });

  @override
  Widget build(BuildContext context) {

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection("pharmacies")
          .doc(pharmacyId)
          .get(),

      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child:
              CircularProgressIndicator(),
            ),
          );
        }

        final data =
        snapshot.data!.data()
        as Map<String, dynamic>;

        return Scaffold(
          appBar: AppBar(
            title: Text(data["name"]),
          ),

          body: Padding(
            padding:
            const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                Text(
                  data["name"],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  data["address"],
                ),

                Text(
                  data["phone"],
                ),

                Text(
                  data["openTime"],
                ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    child: const Text(
                      "Xác nhận nhận tại đây",
                    ),

                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              QRScreen(
                                orderId:
                                DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                              ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}