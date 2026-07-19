import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/auth/login_screen.dart';
import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/user/profile/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color primaryBlue = Color(0xFF1754C8);
  final AuthService authService = AuthService();

  bool loading = true;
  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = authService.currentUser;
    if (user == null) {
      setState(() => loading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!mounted) return;
      setState(() {
        userData = doc.data() ?? {};
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        userData = {};
        loading = false;
      });
    }
  }

  Future<void> logout() async {
    await authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  ImageProvider? avatarImage(String avatarPath) {
    if (avatarPath.isEmpty) return null;
    final file = File(avatarPath);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }

  String avatarText(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return "U";
    return trimmedName[0].toUpperCase();
  }

  String fallbackValue(Object? value) {
    final text = (value ?? "").toString().trim();
    return text.isEmpty ? "Chưa cập nhật" : text;
  }

  @override
  Widget build(BuildContext context) {
    final name = fallbackValue(userData?["name"] == null
        ? authService.currentUser?.displayName
        : userData?["name"]);
    final email = fallbackValue(userData?["email"] ?? authService.currentUser?.email);
    final phone = fallbackValue(userData?["phone"]);
    final birthDate = fallbackValue(userData?["birthDate"]);
    final gender = fallbackValue(userData?["gender"]);
    final address = fallbackValue(userData?["address"]);
    final avatarPath = (userData?["avatarPath"] ?? "").toString();
    final image = avatarImage(avatarPath);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        centerTitle: true,
        title: const Text(
          "Hồ sơ cá nhân",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: "Chỉnh sửa",
            onPressed: () async {
              final changed = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(initialData: userData ?? {}),
                ),
              );
              if (changed == true) {
                loadProfile();
              }
            },
            icon: const Icon(Icons.edit_rounded),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                physics: const BouncingScrollPhysics(),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE1E8F5)),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: primaryBlue,
                          backgroundImage: image,
                          child: image == null
                              ? Text(
                                  avatarText(name),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          email,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _InfoSection(
                    children: [
                      _InfoTile(
                        icon: Icons.phone_outlined,
                        label: "Số điện thoại",
                        value: phone,
                      ),
                      _InfoTile(
                        icon: Icons.cake_outlined,
                        label: "Ngày sinh",
                        value: birthDate,
                      ),
                      _InfoTile(
                        icon: Icons.wc_rounded,
                        label: "Giới tính",
                        value: gender,
                      ),
                      _InfoTile(
                        icon: Icons.location_on_outlined,
                        label: "Địa chỉ",
                        value: address,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: logout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text(
                        "Đăng xuất",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red.shade200),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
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

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E8F5)),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF1754C8)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
