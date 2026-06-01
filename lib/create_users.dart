import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateUsers {
  static Future<void> createDefaultUsers() async {
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;

    // USER
    UserCredential user1 =
    await auth.createUserWithEmailAndPassword(
      email: "phannvhe173453@fpt.edu.vn",
      password: "123456",
    );

    await db.collection("users").doc(user1.user!.uid).set({
      "email": "phannvhe173453@fpt.edu.vn",
      "role": "user",
      "name": "Nguyen Van Phan",
    });

    // PHARMACY
    UserCredential user2 =
    await auth.createUserWithEmailAndPassword(
      email: "phanbg2003@gmail.com",
      password: "123456",
    );

    await db.collection("users").doc(user2.user!.uid).set({
      "email": "phanbg2003@gmail.com",
      "role": "pharmacy",
      "name": "Long Chau Quan 1",
      "pharmacyId": "pharmacy_1",
    });
  }
}