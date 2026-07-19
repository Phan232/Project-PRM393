import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/medicine/medicine_list_screen.dart';
import 'package:shop_app/frontend/user/medicine/purchase_options_screen.dart';
import 'package:shop_app/frontend/user/orders/my_prescriptions_screen.dart';
import 'package:shop_app/frontend/pharmacy/pharmacy_list_screen.dart';
import 'package:shop_app/frontend/user/profile/profile_screen.dart';
import 'package:shop_app/frontend/user/history/history_tabs_screen.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/backend/services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  static const Color primaryBlue = AppColors.primary;
  static const Color primaryGreen = AppColors.secondary;
  static const Color pageBg = AppColors.bgLight;
  static const Color borderColor = AppColors.borderColor;
  static const Color textDark = AppColors.gray900;
  static const Color textMuted = AppColors.gray500;

  final List<_CategoryItem> categories = const [
    _CategoryItem(
      title: "Thuốc cảm\ncúm",
      icon: Icons.medication_liquid_rounded,
      color: Color(0xFFEAF3FF),
      iconColor: Color(0xFF1754C8),
    ),
    _CategoryItem(
      title: "Thuốc đau\nđầu",
      icon: Icons.health_and_safety_rounded,
      color: Color(0xFFEAF8EF),
      iconColor: Color(0xFF11A05D),
    ),
    _CategoryItem(
      title: "Tiêu hóa",
      icon: Icons.restaurant_rounded,
      color: Color(0xFFFFF2E8),
      iconColor: Color(0xFFE56A24),
    ),
    _CategoryItem(
      title: "Vitamin &\nkhoáng chất",
      icon: Icons.inventory_2_rounded,
      color: Color(0xFFFFF4DF),
      iconColor: Color(0xFFE0A11B),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: user == null
              ? null
              : FirebaseFirestore.instance
                  .collection("users")
                  .doc(user.uid)
                  .snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};
            final displayName = (data["name"] ?? user?.displayName ?? "Bạn").toString();
            final avatarPath = (data["avatarPath"] ?? "").toString();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(
                    displayName: displayName,
                    avatarPath: avatarPath,
                    onProfileTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SearchBox(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const MedicineListScreen(autofocusSearch: true),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      _QuickAction(
                        label: "Mua thuốc\ntheo bệnh",
                        icon: Icons.local_pharmacy_rounded,
                        accent: primaryGreen,
                        selected: true,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PurchaseOptionsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        label: "Đơn thuốc\ncủa tôi",
                        icon: Icons.receipt_long_rounded,
                        accent: primaryBlue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyPrescriptionsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        label: "Lịch sử\nđơn",
                        icon: Icons.history_rounded,
                        accent: primaryBlue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HistoryTabsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        label: "Hồ sơ\ncá nhân",
                        icon: Icons.person_outline_rounded,
                        accent: primaryBlue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _PharmacyBanner(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PharmacyListScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Danh mục thuốc",
                        style: TextStyle(
                          color: textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PurchaseOptionsScreen(),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryBlue,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(68, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          "Xem tất cả",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < categories.length; i++) ...[
                        Expanded(child: _CategoryTile(item: categories[i])),
                        if (i != categories.length - 1) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.displayName,
    required this.avatarPath,
    required this.onProfileTap,
  });

  final String displayName;
  final String avatarPath;
  final VoidCallback onProfileTap;

  ImageProvider? get avatarImage {
    if (avatarPath.isEmpty) return null;
    final file = File(avatarPath);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onProfileTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: HomeScreen.primaryBlue,
                backgroundImage: avatarImage,
                child: avatarImage == null
                    ? const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 20,
                      )
                    : null,
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: HomeScreen.primaryBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: onProfileTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Xin chào,",
                  style: TextStyle(
                    color: HomeScreen.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HomeScreen.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded),
          color: HomeScreen.primaryBlue,
          iconSize: 28,
          tooltip: "Thông báo",
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: HomeScreen.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: HomeScreen.primaryBlue,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Tìm thuốc, bệnh, triệu chứng...",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected
                      ? HomeScreen.primaryGreen.withValues(alpha: 0.38)
                      : HomeScreen.borderColor,
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.035),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(icon, color: accent, size: 30),
              ),
            ),
            const SizedBox(height: 9),
            SizedBox(
              height: 30,
              child: Center(
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HomeScreen.textDark,
                    fontSize: 10.5,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PharmacyBanner extends StatelessWidget {
  const _PharmacyBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 86,
        decoration: BoxDecoration(
          color: const Color(0xFFDDEBFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFC8DFFF)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Positioned(
                right: -28,
                bottom: -34,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.38),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Positioned(
                right: 18,
                bottom: 13,
                child: Icon(
                  Icons.location_on_rounded,
                  color: Colors.red,
                  size: 58,
                  shadows: [
                    Shadow(
                      color: Color(0x66000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 18, 104, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Tìm Nhà thuốc",
                      style: TextStyle(
                        color: HomeScreen.primaryBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "LONG CHÂU gần nhất",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: HomeScreen.primaryBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.item});

  final _CategoryItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PurchaseOptionsScreen()),
      ),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.iconColor, size: 22),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: HomeScreen.textDark,
              fontSize: 10.5,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem {
  const _CategoryItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color iconColor;
}
