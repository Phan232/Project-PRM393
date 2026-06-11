import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/symptoms/symptom_screen.dart';
import 'package:shop_app/frontend/user/medicine/medicine_list_screen.dart';

class PurchaseOptionsScreen extends StatelessWidget {
  const PurchaseOptionsScreen({super.key});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Mua thuốc",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _OptionCard(
            icon: Icons.health_and_safety_rounded,
            color: primaryBlue,
            title: "Tìm theo triệu chứng bệnh",
            subtitle: "Nhập triệu chứng hoặc bệnh để xem thuốc gợi ý phù hợp.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SymptomScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _OptionCard(
            icon: Icons.medication_rounded,
            color: primaryGreen,
            title: "Danh sách các loại thuốc",
            subtitle: "Mua lẻ từng thuốc, tìm kiếm theo tên hoặc mô tả.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MedicineListScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5EAF3)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
