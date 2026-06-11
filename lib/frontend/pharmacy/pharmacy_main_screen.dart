import 'package:flutter/material.dart';

import 'package:shop_app/frontend/pharmacy/aggregation_management_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_home_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_profile_screen.dart';
import 'package:shop_app/frontend/pharmacy/process_order_screen.dart';

class PharmacyMainScreen extends StatefulWidget {
  const PharmacyMainScreen({super.key});

  @override
  State<PharmacyMainScreen> createState() => _PharmacyMainScreenState();
}

class _PharmacyMainScreenState extends State<PharmacyMainScreen> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    PharmacyHomeScreen(),
    AggregationManagementScreen(),
    ProcessOrderScreen(),
    PharmacyProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00B050),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_rounded),
            label: "Kho thuốc",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_rounded),
            label: "Gom đơn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_rounded),
            label: "Quét QR",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: "Tài khoản",
          ),
        ],
      ),
    );
  }
}
