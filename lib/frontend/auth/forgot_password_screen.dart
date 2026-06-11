import 'package:flutter/material.dart';

import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_button.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_input.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  bool loading = false;
  final authService = AuthService();

  Future<void> resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      _showSnackBar("Vui lòng nhập email của bạn", isError: true);
      return;
    }

    setState(() {
      loading = true;
    });

    String? error = await authService.resetPassword(
      emailController.text.trim(),
    );

    setState(() {
      loading = false;
    });

    if (!mounted) return;

    if (error != null) {
      _showSnackBar(error, isError: true);
      return;
    }

    _showSnackBar("Đã gửi email đặt lại mật khẩu thành công", isError: false);
    Navigator.pop(context);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFEBF2FC),
        elevation: 0,
        foregroundColor: AppColors.gray900,
        title: const Text(
          "Quên mật khẩu",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBF2FC), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon container
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 64,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "Khôi phục mật khẩu",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gray900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Nhập địa chỉ email đã đăng ký của bạn. Chúng tôi sẽ gửi một liên kết để khôi phục mật khẩu.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.gray500,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Input email
                        AppTextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          hint: "Email của bạn",
                          prefixIcon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 24),

                        // Button submit
                        AppPrimaryButton(
                          label: "Gửi yêu cầu",
                          onPressed: resetPassword,
                          isLoading: loading,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Back to login button
                  AppTextButton(
                    label: "Quay lại Đăng nhập",
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}