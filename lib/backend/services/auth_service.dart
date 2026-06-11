import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_app/backend/services/error_handler.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  // Current User
  User? get currentUser => auth.currentUser;

  // =========================
  // LOGIN
  // =========================
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      final error = ErrorHandler.handleFirebaseAuthException(e);
      return error.message;
    } catch (e) {
      final error = ErrorHandler.handleException(e);
      return error.message;
    }
  }

  // =========================
  // REGISTER
  // =========================
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String adminCode = "",
    String phone = "",
    String address = "",
    String birthDate = "",
    String gender = "",
  }) async {
    try {
      // Nếu đăng ký hiệu thuốc, validate mã hiệu
      if (role == "pharmacy") {
        final isValidCode = await _validatePharmacyCode(adminCode);
        if (!isValidCode) {
          return "Mã hiệu thuốc không đúng";
        }
      }

      UserCredential userCredential =
          await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await db.collection("users").doc(userCredential.user!.uid).set({
        "name": fullName,
        "email": email,
        "role": role,
        "phone": phone,
        "address": address,
        "birthDate": birthDate,
        "gender": gender,
        "avatarText": fullName.trim().isEmpty
            ? "U"
            : fullName.trim()[0].toUpperCase(),
        "createdAt": Timestamp.now(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      final error = ErrorHandler.handleFirebaseAuthException(e);
      return error.message;
    } catch (e) {
      final error = ErrorHandler.handleException(e);
      return error.message;
    }
  }

  // =========================
  // VALIDATE PHARMACY CODE
  // =========================
  Future<bool> _validatePharmacyCode(String code) async {
    try {
      final doc = await db.collection("pharmacyCodes").doc(code).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  // =========================
  // GET ROLE
  // =========================
  Future<String> getRole() async {
    try {
      User? user = auth.currentUser;

      if (user == null) {
        return "user";
      }

      DocumentSnapshot doc =
          await db.collection("users").doc(user.uid).get();

      if (!doc.exists) {
        return "user";
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

      return data["role"] ?? "user";
    } catch (e) {
      return "user";
    }
  }

  // =========================
  // RESET PASSWORD
  // =========================
  Future<String?> resetPassword(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      final error = ErrorHandler.handleFirebaseAuthException(e);
      return error.message;
    } catch (e) {
      final error = ErrorHandler.handleException(e);
      return error.message;
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    await auth.signOut();
  }

  // =========================
  // GET PHARMACY ID
  // =========================
  Future<String> getPharmacyId() async {
    try {
      User? user = auth.currentUser;
      if (user == null) {
        return "pharmacy_1";
      }

      DocumentSnapshot doc =
          await db.collection("users").doc(user.uid).get();

      if (!doc.exists) {
        return "pharmacy_1";
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

      return data["pharmacyId"] ?? "pharmacy_1";
    } catch (e) {
      return "pharmacy_1";
    }
  }
}
