import 'package:flutter/material.dart';

import 'package:shop_app/frontend/admin/admin_main_screen.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/frontend/shipper/shipper_main_screen.dart';
import 'package:shop_app/frontend/user/home/home_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_main_screen.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_button.dart';
import 'package:shop_app/frontend/shared/widgets/common/app_input.dart';
import 'package:shop_app/frontend/auth/forgot_password_screen.dart';
import 'package:shop_app/frontend/auth/register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final authService = AuthService();

  bool loading = false;
  bool googleLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      NotificationHelper.warning(context, 'Vui lòng nhập email hoặc số điện thoại');
      return;
    }

    if (password.isEmpty) {
      NotificationHelper.warning(context, 'Vui lòng nhập mật khẩu');
      return;
    }

    setState(() => loading = true);

    final error = await authService.login(
      email: email,
      password: password,
    );

    if (!mounted) return;
    setState(() => loading = false);

    if (error != null) {
      NotificationHelper.error(context, error);
      return;
    }

    await goToHomeByRole();
  }

  Future<void> loginWithGoogle() async {
    setState(() => googleLoading = true);

    final error = await authService.signInWithGoogle();

    if (!mounted) return;
    setState(() => googleLoading = false);

    if (error != null) {
      if (error.contains("hủy")) {
        NotificationHelper.warning(context, error);
      } else {
        NotificationHelper.error(context, error);
      }
      return;
    }

    await goToHomeByRole();
  }

  Future<void> goToHomeByRole() async {
    final role = await authService.getRole();

    if (!mounted) return;

    if (role == "admin") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminMainScreen()),
      );
    } else if (role == "pharmacy") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PharmacyMainScreen()),
      );
    } else if (role == "shipper") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ShipperMainScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  // Logo
                  Hero(
                    tag: 'app_logo',
                    child: Image.asset(
                      "assets/logo.png",
                      height: 54,
                      errorBuilder: (context, error, stackTrace) => const Text(
                        "NHÀ THUỐC LONG CHÂU",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Card Container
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Chào mừng bạn!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gray900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Đăng nhập để tiếp tục sử dụng ứng dụng",
                          style: TextStyle(
                            color: AppColors.gray500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 28),
                        
                        // Inputs
                        AppTextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          hint: "Số điện thoại / Email",
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 16),
                        AppPasswordField(
                          controller: passwordController,
                          hint: "Mật khẩu",
                        ),
                        const SizedBox(height: 8),
                        
                        // Forgot Password link
                        Align(
                          alignment: Alignment.centerRight,
                          child: AppTextButton(
                            label: "Quên mật khẩu?",
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Login Button
                        AppPrimaryButton(
                          label: "Đăng nhập",
                          onPressed: login,
                          isLoading: loading,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Google Sign In & Register links
                  Column(
                    children: [
                      const Row(
                        children: [
                          Expanded(child: Divider(color: AppColors.borderColor)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "hoặc",
                              style: TextStyle(color: AppColors.gray400, fontSize: 13),
                            ),
                          ),
                          Expanded(child: Divider(color: AppColors.borderColor)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Google Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.borderColor, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                          ),
                          onPressed: googleLoading ? null : loginWithGoogle,
                          icon: googleLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.g_mobiledata,
                                  color: Colors.red,
                                  size: 28,
                                ),
                          label: Text(
                            googleLoading
                                ? "Dang dang nhap..."
                                : "Dang nhap voi Google",
                            style: TextStyle(
                              color: AppColors.gray700,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Navigation to Register
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Chưa có tài khoản? ",
                            style: TextStyle(color: AppColors.gray600, fontSize: 14),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Đăng ký ngay",
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
