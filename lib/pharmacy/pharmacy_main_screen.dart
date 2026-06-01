import 'package:flutter/material.dart';

import 'pharmacy_home_screen.dart';
import 'process_order_screen.dart';
import 'pharmacy_profile_screen.dart';
import 'aggregation_management_screen.dart';

class PharmacyMainScreen extends StatefulWidget {
  const PharmacyMainScreen({super.key});

  @override
  State<PharmacyMainScreen> createState() =>
      _PharmacyMainScreenState();
}

class _PharmacyMainScreenState
    extends State<PharmacyMainScreen> {

  int currentIndex = 0;

  final List<Widget> screens = [
    const PharmacyHomeScreen(),
    const AggregationManagementScreen(),
    const ProcessOrderScreen(),
    const PharmacyProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00B050),
        unselectedItemColor: Colors.grey,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Trang chủ",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: "Gom đơn",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: "Quét QR",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Tài khoản",
          ),
        ],
      ),
    );
  }
}