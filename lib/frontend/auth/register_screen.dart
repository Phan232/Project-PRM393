import 'package:flutter/material.dart';

import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_button.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_input.dart';
import 'package:shop_app/frontend/auth/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final birthDateController = TextEditingController();
  final adminCodeController = TextEditingController();

  String role = "user";
  String gender = "";
  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    addressController.dispose();
    birthDateController.dispose();
    adminCodeController.dispose();
    super.dispose();
  }

  Future<void> pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: now,
    );

    if (picked == null) return;
    setState(() {
      birthDateController.text =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    });
  }

  Future<void> register() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập họ tên, email và mật khẩu"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => loading = true);

    final error = await AuthService().register(
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      role: role,
      adminCode: adminCodeController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      birthDate: birthDateController.text.trim(),
      gender: gender,
    );

    if (!mounted) return;
    setState(() => loading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Đăng ký tài khoản thành công!"),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = role == "user"
        ? AppColors.primary
        : role == "pharmacy"
            ? AppColors.secondary
            : Colors.deepOrange;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFE),
        elevation: 0,
        foregroundColor: AppColors.gray900,
        title: const Text(
          "Tạo tài khoản mới",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              // Role selector card
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _RoleButton(
                        selected: role == "user",
                        icon: Icons.person_rounded,
                        label: "Người dùng",
                        color: AppColors.primary,
                        onTap: () => setState(() => role = "user"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _RoleButton(
                        selected: role == "pharmacy",
                        icon: Icons.local_pharmacy_rounded,
                        label: "Nhà thuốc",
                        color: AppColors.secondary,
                        onTap: () => setState(() => role = "pharmacy"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _RoleButton(
                        selected: role == "shipper",
                        icon: Icons.delivery_dining_rounded,
                        label: "Shipper",
                        color: Colors.deepOrange,
                        onTap: () => setState(() => role = "shipper"),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form fields card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: themeColor.withValues(alpha: 0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: nameController,
                      hint: role == "user"
                          ? "Họ và tên"
                          : role == "pharmacy"
                              ? "Tên hiệu thuốc"
                              : "Tên shipper",
                      prefixIcon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      hint: "Email",
                      prefixIcon: Icons.email_outlined,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: passwordController,
                      obscureText: true,
                      hint: "Mật khẩu",
                      prefixIcon: Icons.lock_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      hint: "Số điện thoại",
                      prefixIcon: Icons.phone_outlined,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: pickBirthDate,
                      behavior: HitTestBehavior.opaque,
                      child: AbsorbPointer(
                        child: AppTextField(
                          controller: birthDateController,
                          readOnly: true,
                          hint: "Ngày sinh",
                          prefixIcon: Icons.cake_outlined,
                          suffixIcon: Icons.calendar_month_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: gender.isEmpty ? null : gender,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.gray900,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: "Giới tính",
                        hintStyle: const TextStyle(color: AppColors.gray400),
                        prefixIcon: const Icon(Icons.wc_rounded, color: AppColors.gray400),
                        filled: true,
                        fillColor: AppColors.gray50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: const BorderSide(color: AppColors.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: const BorderSide(color: AppColors.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: BorderSide(color: themeColor, width: 2),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: "Nam", child: Text("Nam")),
                        DropdownMenuItem(value: "Nữ", child: Text("Nữ")),
                        DropdownMenuItem(value: "Khác", child: Text("Khác")),
                      ],
                      onChanged: (value) => setState(() => gender = value ?? ""),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: addressController,
                      hint: "Địa chỉ",
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    if (role == "pharmacy") ...[
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: adminCodeController,
                        hint: "Mã đăng ký nhà thuốc",
                        prefixIcon: Icons.verified_user_outlined,
                      ),
                    ],
                    const SizedBox(height: 28),
                    
                    // Register button
                    AppPrimaryButton(
                      label: "Tạo tài khoản",
                      onPressed: register,
                      isLoading: loading,
                      backgroundColor: themeColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Back to login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Đã có tài khoản? ",
                    style: TextStyle(color: AppColors.gray600, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      "Đăng nhập ngay",
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.08) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : Colors.transparent, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? color : AppColors.gray400,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : AppColors.gray600,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
