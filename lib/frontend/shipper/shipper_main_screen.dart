import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:shop_app/backend/services/auth_service.dart';
import 'package:shop_app/frontend/auth/login_screen.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';

class ShipperMainScreen extends StatefulWidget {
  const ShipperMainScreen({super.key});

  @override
  State<ShipperMainScreen> createState() => _ShipperMainScreenState();
}

class _ShipperMainScreenState extends State<ShipperMainScreen> {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  final AuthService _authService = AuthService();
  String shipperId = "";
  String shipperName = "Shipper";
  bool loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadShipper();
  }

  Future<void> _loadShipper() async {
    final user = _authService.currentUser;
    if (user == null) {
      if (mounted) setState(() => loadingProfile = false);
      return;
    }

    String name = user.displayName ?? "Shipper";
    final doc =
        await FirebaseFirestore.instance.collection("users").doc(user.uid).get();
    final data = doc.data();
    if (data != null) {
      name = (data["name"] ?? name).toString();
    }

    if (!mounted) return;
    setState(() {
      shipperId = user.uid;
      shipperName = name;
      loadingProfile = false;
    });
  }

  Future<Position?> _getCurrentPosition() async {
    final messenger = ScaffoldMessenger.of(context);
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Vui lòng bật GPS trên thiết bị")),
      );
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Cần cấp quyền vị trí để giao hàng")),
      );
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<void> _acceptOrder(String orderId) async {
    final position = await _getCurrentPosition();
    if (position == null) return;

    await FirebaseFirestore.instance.collection("orders").doc(orderId).update({
      "status": "delivering",
      "deliveryStatus": "on_the_way",
      "shipperId": shipperId,
      "shipperName": shipperName,
      "courierLat": position.latitude,
      "courierLng": position.longitude,
      "lastLocationAt": Timestamp.now(),
      "startedDeliveryAt": Timestamp.now(),
      "updatedAt": Timestamp.now(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã nhận đơn giao và cập nhật GPS")),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingProfile) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Shipper giao thuốc",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: "Đăng xuất",
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: Colors.red),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("receiveType", isEqualTo: "delivery")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = (snapshot.data?.docs ?? []).where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = (data["status"] ?? "").toString();
            final assignedShipper = (data["shipperId"] ?? "").toString();
            return (status == "ready" && assignedShipper == shipperId) ||
                (status == "delivering" && assignedShipper == shipperId);
          }).toList();

          if (orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.delivery_dining_outlined,
                      size: 78,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Chưa có đơn cần giao",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                    "Đơn sẽ xuất hiện khi hiệu thuốc chuẩn bị xong và gán cho bạn giao.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data() as Map<String, dynamic>;
              final status = (data["status"] ?? "").toString();
              final address = (data["deliveryAddress"] ??
                      data["address"] ??
                      "Chưa có địa chỉ")
                  .toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: status == "ready"
                              ? Colors.orange.withValues(alpha: 0.12)
                              : primaryGreen.withValues(alpha: 0.12),
                          child: Icon(
                            status == "ready"
                                ? Icons.inventory_2_rounded
                                : Icons.delivery_dining_rounded,
                            color:
                                status == "ready" ? Colors.orange : primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "#${doc.id}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                status == "ready"
                                    ? "Sẵn sàng nhận giao"
                                    : "Đang giao",
                                style: TextStyle(
                                  color: status == "ready"
                                      ? Colors.orange
                                      : primaryGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(data["totalPrice"] ?? 0),
                          style: const TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: status == "ready"
                          ? ElevatedButton.icon(
                              onPressed: () => _acceptOrder(doc.id),
                              icon: const Icon(Icons.delivery_dining_rounded),
                              label: const Text(
                                "Nhận giao đơn này",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                              ),
                            )
                          : OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ShipperDeliveryDetailScreen(
                                      orderId: doc.id,
                                      shipperId: shipperId,
                                      shipperName: shipperName,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.map_rounded),
                              label: const Text(
                                "Mở bản đồ giao hàng",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ShipperDeliveryDetailScreen extends StatelessWidget {
  const ShipperDeliveryDetailScreen({
    super.key,
    required this.orderId,
    required this.shipperId,
    required this.shipperName,
  });

  final String orderId;
  final String shipperId;
  final String shipperName;

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  Future<Position?> _getCurrentPosition(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Vui lòng bật GPS trên thiết bị")),
      );
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Cần cấp quyền vị trí để cập nhật GPS")),
      );
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<void> _updateGps(BuildContext context) async {
    final position = await _getCurrentPosition(context);
    if (position == null) return;

    await FirebaseFirestore.instance.collection("orders").doc(orderId).update({
      "courierLat": position.latitude,
      "courierLng": position.longitude,
      "shipperId": shipperId,
      "shipperName": shipperName,
      "lastLocationAt": Timestamp.now(),
      "updatedAt": Timestamp.now(),
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã cập nhật vị trí GPS")),
    );
  }

  Future<void> _completeDelivery(
    BuildContext context, {
    bool popAfter = true,
  }) async {
    final position = await _getCurrentPosition(context);

    final updates = <String, dynamic>{
      "status": "completed",
      "deliveryStatus": "delivered",
      "shipperId": shipperId,
      "shipperName": shipperName,
      "deliveredAt": Timestamp.now(),
      "completedAt": Timestamp.now(),
      "updatedAt": Timestamp.now(),
    };

    if (position != null) {
      updates["courierLat"] = position.latitude;
      updates["courierLng"] = position.longitude;
      updates["lastLocationAt"] = Timestamp.now();
    }

    await FirebaseFirestore.instance
        .collection("orders")
        .doc(orderId)
        .update(updates);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã xác nhận giao hàng thành công")),
    );
    if (popAfter) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Bản đồ giao hàng",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Không tìm thấy đơn giao"));
          }

          final data = snapshot.data!.data() ?? {};
          final store = LatLng(
            _readDouble(data, "storeLat", 10.7769),
            _readDouble(data, "storeLng", 106.7009),
          );
          final customer = LatLng(
            _readDouble(data, "customerLat", store.latitude + 0.018),
            _readDouble(data, "customerLng", store.longitude + 0.022),
          );
          final courier = LatLng(
            _readDouble(data, "courierLat", store.latitude),
            _readDouble(data, "courierLng", store.longitude),
          );
          final distance = _distanceKm(courier, customer);
          final eta = max(3, (distance / 0.45).ceil());

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                height: 330,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: courier,
                    initialZoom: 14,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: "com.example.shop_app",
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [store, courier, customer],
                          color: primaryBlue,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        _marker(store, Icons.local_pharmacy, primaryBlue),
                        _marker(courier, Icons.delivery_dining, Colors.orange),
                        _marker(customer, Icons.home_rounded, primaryGreen),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Thông tin giao hàng",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    _InfoLine(
                      icon: Icons.person_outline,
                      label: "Khách",
                      value: (data["customerName"] ?? "").toString(),
                    ),
                    _InfoLine(
                      icon: Icons.phone_outlined,
                      label: "SĐT",
                      value: (data["phone"] ?? "").toString(),
                    ),
                    _InfoLine(
                      icon: Icons.location_on_outlined,
                      label: "Địa chỉ",
                      value: (data["deliveryAddress"] ??
                              data["address"] ??
                              "Đang cập nhật")
                          .toString(),
                    ),
                    _InfoLine(
                      icon: Icons.gps_fixed_rounded,
                      label: "GPS",
                      value:
                          "${courier.latitude.toStringAsFixed(5)}, ${courier.longitude.toStringAsFixed(5)}",
                    ),
                    _InfoLine(
                      icon: Icons.route_rounded,
                      label: "Còn lại",
                      value: "${distance.toStringAsFixed(1)} km • $eta phút",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _updateGps(context),
                  icon: const Icon(Icons.my_location_rounded),
                  label: const Text(
                    "Cập nhật GPS hiện tại",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _completeDelivery(context),
                  icon: const Icon(Icons.task_alt_rounded),
                  label: const Text(
                    "Xác nhận đã giao",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Marker _marker(LatLng point, IconData icon, Color color) {
    return Marker(
      point: point,
      width: 46,
      height: 46,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  double _readDouble(Map<String, dynamic> data, String key, double fallback) {
    final value = data[key];
    if (value is num) return value.toDouble();
    return double.tryParse("$value") ?? fallback;
  }

  double _distanceKm(LatLng from, LatLng to) {
    const radius = 6371.0;
    final dLat = _toRadians(to.latitude - from.latitude);
    final dLng = _toRadians(to.longitude - from.longitude);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(from.latitude)) *
            cos(_toRadians(to.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return radius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRadians(double degrees) => degrees * pi / 180;
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ShipperDeliveryDetailScreen.primaryBlue, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 72,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "Đang cập nhật" : value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
