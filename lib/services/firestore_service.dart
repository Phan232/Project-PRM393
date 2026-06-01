import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore db =
      FirebaseFirestore.instance;

  Future<List<QueryDocumentSnapshot>>
  getSymptoms() async {
    var snapshot =
    await db.collection("symptoms").get();

    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot>>
  getMedicinesBySymptom(
      String symptom) async {
    var snapshot = await db
        .collection("medicines")
        .where(
      "symptoms",
      arrayContains: symptom,
    )
        .get();

    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot>>
  getPharmacies() async {
    var snapshot =
    await db.collection("pharmacies").get();

    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot>>
  getPrescriptionsBySymptom(
      String symptom) async {
    var snapshot = await db
        .collection("prescriptions")
        .where(
      "symptoms",
      arrayContains: symptom,
    )
        .get();

    return snapshot.docs;
  }
}