import 'package:flutter/material.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/admin/admin_main_screen.dart';
import 'package:shop_app/frontend/auth/login_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_main_screen.dart';
import 'package:shop_app/frontend/shipper/shipper_main_screen.dart';
import 'package:shop_app/frontend/user/home/home_screen.dart';

class AuthNavigation {
  static Widget homeScreenForRole(String role) {
    switch (role) {
      case 'admin':
        return const AdminMainScreen();
      case 'pharmacy':
        return const PharmacyMainScreen();
      case 'shipper':
        return const ShipperMainScreen();
      default:
        return HomeScreen();
    }
  }

  static Future<void> navigateByRole(BuildContext context) async {
    final authService = AuthService();

    if (authService.currentUser == null) {
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    final role = await authService.getRole();
    if (!context.mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => homeScreenForRole(role)),
    );
  }
}
