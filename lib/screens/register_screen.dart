import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService authService = AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final adminCodeController = TextEditingController();
  final fullNameController = TextEditingController();

  String role = "user";
  bool loading = false;

  // Định nghĩa màu sắc thương hiệu
  final Color primaryBlue = const Color(0xFF0052CC);
  final Color primaryOrange = const Color(0xFFFF9A00);
  final Color primaryGreen = const Color(0xFF00B050);

  Future<void> register() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        confirmPasswordController.text.trim().isEmpty) {
      _showSnackBar("Vui lòng nhập đầy đủ thông tin", isError: true);
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showSnackBar("Mật khẩu xác nhận không khớp", isError: true);
      return;
    }

    if (role == "pharmacy") {
      if (adminCodeController.text.trim() != "atphan") {
        _showSnackBar("Mã kích hoạt hiệu thuốc không đúng", isError: true);
        return;
      }
    }

    setState(() {
      loading = true;
    });

    String? error = await authService.register(
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      role: role,
      adminCode: adminCodeController.text.trim(),
    );

    setState(() {
      loading = false;
    });

    if (!mounted) return;

    if (error != null) {
      _showSnackBar(error, isError: true);
      return;
    }

    _showSnackBar("Đăng ký thành công", isError: false);
    Navigator.pop(context);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : primaryGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    adminCodeController.dispose();
    fullNameController.dispose();
    super.dispose();
  }

  // Hàm tạo giao diện cho TextField phẳng bo tròn bóng bẩy
  InputDecoration _customInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey.shade500),
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: role == "user" ? primaryBlue.withOpacity(0.3) : primaryGreen.withOpacity(0.3), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color currentThemeColor = role == "user" ? primaryBlue : primaryGreen;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryBlue),
        title: Text(
          "Đăng ký tài khoản",
          style: TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: currentThemeColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  role == "user" ? Icons.person_add_alt_1_rounded : Icons.local_pharmacy_rounded,
                  size: 48,
                  color: currentThemeColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Tạo tài khoản mới",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Đăng ký nhanh chóng để sử dụng đầy đủ tính năng",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
              const SizedBox(height: 30),

              // Form Nhập liệu
              TextField(
                controller: fullNameController,
                decoration: _customInputDecoration(
                  role == "user" ? "Họ và tên người dùng" : "Tên hiệu thuốc/chi nhánh",
                  role == "user" ? Icons.person_outline : Icons.local_pharmacy_outlined,
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _customInputDecoration("Địa chỉ Email", Icons.email_outlined),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: _customInputDecoration("Mật khẩu tài khoản", Icons.lock_outline),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: _customInputDecoration("Xác nhận lại mật khẩu", Icons.lock_reset_outlined),
              ),
              const SizedBox(height: 24),

              // Chọn loại tài khoản tùy biến cao cấp (Thay cho Radio)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
                  child: Text(
                    "Loại tài khoản của bạn",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => role = "user"),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: role == "user" ? primaryBlue.withOpacity(0.08) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: role == "user" ? primaryBlue : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_rounded, color: role == "user" ? primaryBlue : Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              "Khách hàng",
                              style: TextStyle(
                                color: role == "user" ? primaryBlue : Colors.grey.shade700,
                                fontWeight: role == "user" ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => role = "pharmacy"),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: role == "pharmacy" ? primaryGreen.withOpacity(0.08) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: role == "pharmacy" ? primaryGreen : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_pharmacy_rounded, color: role == "pharmacy" ? primaryGreen : Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              "Nhà thuốc",
                              style: TextStyle(
                                color: role == "pharmacy" ? primaryGreen : Colors.grey.shade700,
                                fontWeight: role == "pharmacy" ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (role == "pharmacy") ...[
                const SizedBox(height: 16),
                TextField(
                  controller: adminCodeController,
                  decoration: _customInputDecoration("Mã kích hoạt hiệu thuốc liên kết", Icons.key_outlined),
                ),
              ],

              const SizedBox(height: 36),

              // Nút Đăng ký
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentThemeColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          "Đăng ký tài khoản",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}