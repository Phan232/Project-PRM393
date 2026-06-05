import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  static const String pharmacyCode = "atphan";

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
      // Phân biệt lỗi email/password
      switch (e.code) {
        case 'user-not-found':
          return '❌ Email không tồn tại trong hệ thống';
        case 'wrong-password':
          return '🔒 Mật khẩu không chính xác';
        case 'invalid-email':
          return '📧 Email không hợp lệ';
        case 'user-disabled':
          return '🚫 Tài khoản đã bị vô hiệu hóa';
        case 'invalid-credential':
          return '❌ Email hoặc mật khẩu không đúng';
        case 'too-many-requests':
          return '⏱️ Quá nhiều lần thử. Vui lòng thử lại sau';
        default:
          return e.message ?? 'Đã xảy ra lỗi khi đăng nhập';
      }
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
      // Nếu đăng ký hiệu thuốc
      if (role == "pharmacy" &&
          adminCode != pharmacyCode) {
        return "Mã hiệu thuốc không đúng";
      }

      UserCredential userCredential =
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await db
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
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
      return e.message;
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

      Map<String, dynamic> data =
      doc.data() as Map<String, dynamic>;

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
      await auth.sendPasswordResetEmail(
        email: email,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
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

      Map<String, dynamic> data =
      doc.data() as Map<String, dynamic>;

      return data["pharmacyId"] ?? "pharmacy_1";
    } catch (e) {
      return "pharmacy_1";
    }
  }
}
