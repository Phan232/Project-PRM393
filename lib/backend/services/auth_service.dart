import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shop_app/backend/services/error_handler.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn();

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
  // GOOGLE LOGIN
  // =========================
  Future<String?> signInWithGoogle() async {
    try {
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return "Đã hủy đăng nhập Google";
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await auth.signInWithCredential(credential);
      await _createUserDocumentIfNeeded(userCredential.user);

      return null;
    } on FirebaseAuthException catch (e) {
      final error = ErrorHandler.handleFirebaseAuthException(e);
      return error.message;
    } on PlatformException catch (e) {
      final message = e.message ?? "";
      if (e.code == "sign_in_failed" && message.contains("ApiException: 10")) {
        return "Google Sign-In chua duoc cau hinh dung SHA-1/SHA-256 hoac google-services.json cho Android.";
      }
      return "Khong dang nhap Google duoc: ${e.message ?? e.code}";
    } catch (e) {
      final error = ErrorHandler.handleException(e);
      return error.message;
    }
  }

  Future<void> _createUserDocumentIfNeeded(User? user) async {
    if (user == null) return;

    final userRef = db.collection("users").doc(user.uid);
    final doc = await userRef.get();

    if (doc.exists) {
      await userRef.set({
        "email": user.email ?? "",
        "lastLoginAt": Timestamp.now(),
      }, SetOptions(merge: true));
      return;
    }

    final displayName = user.displayName?.trim() ?? "";
    final fallbackName = user.email?.split("@").first ?? "User";
    final name = displayName.isEmpty ? fallbackName : displayName;

    await userRef.set({
      "name": name,
      "email": user.email ?? "",
      "role": "user",
      "phone": user.phoneNumber ?? "",
      "address": "",
      "birthDate": "",
      "gender": "",
      "avatarText": name.trim().isEmpty ? "U" : name.trim()[0].toUpperCase(),
      "authProvider": "google",
      "createdAt": Timestamp.now(),
      "lastLoginAt": Timestamp.now(),
    });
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
    await googleSignIn.signOut();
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
