import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.initialData});

  final Map<String, dynamic> initialData;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color primaryBlue = Color(0xFF1754C8);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final birthDateController = TextEditingController();
  final addressController = TextEditingController();
  final imagePicker = ImagePicker();

  String gender = "";
  String avatarPath = "";
  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameController.text = (widget.initialData["name"] ?? "").toString();
    phoneController.text = (widget.initialData["phone"] ?? "").toString();
    birthDateController.text =
        (widget.initialData["birthDate"] ?? "").toString();
    addressController.text = (widget.initialData["address"] ?? "").toString();
    gender = (widget.initialData["gender"] ?? "").toString();
    avatarPath = (widget.initialData["avatarPath"] ?? "").toString();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    birthDateController.dispose();
    addressController.dispose();
    super.dispose();
  }

  ImageProvider? avatarImage() {
    if (avatarPath.isEmpty) return null;
    final file = File(avatarPath);
    if (!file.existsSync()) return null;
    return FileImage(file);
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
    birthDateController.text =
        "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
  }

  Future<void> save() async {
    final user = AuthService().currentUser;
    if (user == null || saving) return;

    setState(() => saving = true);
    try {
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "name": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "birthDate": birthDateController.text.trim(),
        "gender": gender,
        "address": addressController.text.trim(),
        "avatarPath": avatarPath,
        "updatedAt": Timestamp.now(),
      }, SetOptions(merge: true));
    } catch (error) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Không thể lưu hồ sơ: $error")),
      );
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryBlue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE1E8F5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE1E8F5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryBlue, width: 1.4),
      ),
    );
  }

  Future<void> pickAvatar(ImageSource source) async {
    final image = await imagePicker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 900,
    );
    if (image == null) return;
    setState(() => avatarPath = image.path);
  }

  void showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_rounded),
                  title: const Text("Chụp ảnh"),
                  onTap: () {
                    Navigator.pop(context);
                    pickAvatar(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text("Chọn từ album"),
                  onTap: () {
                    Navigator.pop(context);
                    pickAvatar(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = avatarImage();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        centerTitle: true,
        title: const Text(
          "Chỉnh sửa hồ sơ",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: primaryBlue,
                    backgroundImage: image,
                    child: image == null
                        ? const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 46,
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: InkWell(
                      onTap: showAvatarPicker,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: primaryBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: nameController,
              inputFormatters: VietnameseText.inputFormattersFor(),
              decoration: inputDecoration("Tên người dùng", Icons.badge_outlined),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: inputDecoration("Số điện thoại", Icons.phone_outlined),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: birthDateController,
              readOnly: true,
              onTap: pickBirthDate,
              decoration: inputDecoration("Ngày sinh", Icons.cake_outlined),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: gender.isEmpty ? null : gender,
              decoration: inputDecoration("Giới tính", Icons.wc_rounded),
              items: const [
                DropdownMenuItem(value: "Nam", child: Text("Nam")),
                DropdownMenuItem(value: "Nữ", child: Text("Nữ")),
                DropdownMenuItem(value: "Khác", child: Text("Khác")),
              ],
              onChanged: (value) => setState(() => gender = value ?? ""),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: addressController,
              maxLines: 2,
              inputFormatters: VietnameseText.inputFormattersFor(
                keyboardType: TextInputType.multiline,
              ),
              decoration: inputDecoration("Địa chỉ", Icons.location_on_outlined),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: saving ? null : save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Text(
                        "Lưu thay đổi",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
