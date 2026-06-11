import 'package:flutter/material.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_info_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_order_history_screen.dart';
import 'package:shop_app/frontend/auth/login_screen.dart';
import 'package:shop_app/backend/services/auth_service.dart';

class PharmacyProfileScreen extends StatelessWidget {
  const PharmacyProfileScreen({super.key});

  final Color primaryGreen = const Color(0xFF00B050);

  Future<void> logout(BuildContext context) async {
    await AuthService().logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F9FA,
      ), // Nền xám cực nhẹ giúp khối trắng nổi lên
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Tài khoản hiệu thuốc",
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Khối thông tin nhà thuốc phía trên
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 24,
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: primaryGreen.withValues(alpha: 0.15),
                          width: 4,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: const Color(
                          0xFFE6F7ED,
                        ), // Nền xanh lá nhạt
                        child: Icon(
                          Icons.local_pharmacy_rounded,
                          size: 42,
                          color: primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Long Châu Pharmacy",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F7ED),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "Đối tác chính thức • ID: LC-9921",
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Khối danh sách Menu tính năng dạng Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildMenuTile(
                        icon: Icons.store_rounded,
                        title: "Thông tin cửa hàng",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PharmacyInfoScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: Colors.grey.shade100,
                        indent: 56,
                      ),
                      _buildMenuTile(
                        icon: Icons.history_rounded,
                        title: "Lịch sử đơn hàng",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const PharmacyOrderHistoryScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: Colors.grey.shade100,
                        indent: 56,
                      ),
                      _buildMenuTile(
                        icon: Icons.security_rounded,
                        title: "Bảo mật tài khoản",
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),

              // Nút Đăng xuất đặt gọn gàng ở dưới cùng
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    label: const Text(
                      "Đăng xuất tài khoản",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade600,
                      side: BorderSide(color: Colors.red.shade200, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => logout(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget bổ trợ tạo các hàng menu sạch đẹp và tái sử dụng tốt
  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F7ED),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: primaryGreen, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: Colors.grey.shade400,
        size: 22,
      ),
      onTap: onTap,
    );
  }
}
