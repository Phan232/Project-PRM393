import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:shop_app/frontend/user/orders/order_flow_helpers.dart';

class DeliveryTrackingScreen extends StatelessWidget {
  const DeliveryTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: OrderFlowHelpers.primaryBlue,
        title: const Text(
          'Theo dõi giao hàng',
          style: TextStyle(
            color: OrderFlowHelpers.primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Không tìm thấy đơn hàng'));
          }

          final data = snapshot.data!.data() ?? {};
          final status = (data['status'] ?? 'pending').toString();
          final store = LatLng(
            OrderFlowHelpers.readDouble(data, 'storeLat', 10.7769),
            OrderFlowHelpers.readDouble(data, 'storeLng', 106.7009),
          );
          final customer = LatLng(
            OrderFlowHelpers.readDouble(data, 'customerLat', store.latitude + 0.018),
            OrderFlowHelpers.readDouble(data, 'customerLng', store.longitude + 0.022),
          );
          final courier = LatLng(
            OrderFlowHelpers.readDouble(data, 'courierLat', store.latitude),
            OrderFlowHelpers.readDouble(data, 'courierLng', store.longitude),
          );
          final distance = _distanceKm(courier, customer);
          final eta = max(3, (distance / 0.45).ceil());
          final shipperName = (data['shipperName'] ?? 'Chưa có shipper').toString();
          final lastLocationAt = data['lastLocationAt'];

          return ListView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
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
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.shop_app',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [store, courier, customer],
                          color: OrderFlowHelpers.primaryBlue,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        _marker(
                          store,
                          Icons.local_pharmacy_rounded,
                          OrderFlowHelpers.primaryBlue,
                        ),
                        _marker(courier, Icons.delivery_dining_rounded, Colors.orange),
                        _marker(
                          customer,
                          Icons.home_rounded,
                          OrderFlowHelpers.primaryGreen,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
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
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: OrderFlowHelpers.primaryGreen
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.gps_fixed_rounded,
                            color: OrderFlowHelpers.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status == 'delivering'
                                    ? 'GPS shipper đang cập nhật'
                                    : 'Đang chờ shipper nhận đơn',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                OrderFlowHelpers.statusLabel(status, 'delivery'),
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricTile(
                            label: 'Còn lại',
                            value: '${distance.toStringAsFixed(1)} km',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MetricTile(
                            label: 'Dự kiến',
                            value: '$eta phút',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _GpsLine(label: 'Shipper', value: shipperName),
                    _GpsLine(
                      label: 'GPS',
                      value:
                          '${courier.latitude.toStringAsFixed(5)}, ${courier.longitude.toStringAsFixed(5)}',
                    ),
                    _GpsLine(
                      label: 'Cập nhật',
                      value: lastLocationAt is Timestamp
                          ? OrderFlowHelpers.formatDateTime(lastLocationAt.toDate())
                          : 'Chưa có vị trí thực',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _DeliveryInstructionCard(data: data),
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(12),
      ),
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
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }
}

class _GpsLine extends StatelessWidget {
  const _GpsLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryInstructionCard extends StatelessWidget {
  const _DeliveryInstructionCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final name = (data['customerName'] ?? '').toString();
    final phone = (data['phone'] ?? '').toString();
    final address =
        (data['deliveryAddress'] ?? data['address'] ?? '').toString();

    return Container(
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
            'Thông tin giao thuốc',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _InfoLine(icon: Icons.person_outline, label: 'Người nhận', value: name),
          _InfoLine(icon: Icons.phone_outlined, label: 'SĐT', value: phone),
          _InfoLine(
            icon: Icons.location_on_outlined,
            label: 'Địa chỉ',
            value: address,
          ),
        ],
      ),
    );
  }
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
          Icon(icon, color: OrderFlowHelpers.primaryBlue, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Đang cập nhật' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
