import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderStepInfo {
  const OrderStepInfo({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String key;
  final String title;
  final String description;
  final IconData icon;
}

class OrderFlowHelpers {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  static final List<String> _baseOrder = [
    'pending',
    'preparing',
    'ready',
    'completed',
  ];

  static final List<String> _deliveryOrder = [
    'pending',
    'preparing',
    'ready',
    'delivering',
    'completed',
  ];

  static List<OrderStepInfo> stepsFor(String receiveType) {
    final delivery = receiveType == 'delivery';
    return [
      const OrderStepInfo(
        key: 'pending',
        title: 'Đã đặt đơn',
        description: 'Hệ thống đã nhận yêu cầu mua thuốc của bạn.',
        icon: Icons.receipt_long_rounded,
      ),
      const OrderStepInfo(
        key: 'preparing',
        title: 'Đang chuẩn bị',
        description: 'Nhà thuốc đang kiểm tra tồn kho và chuẩn bị thuốc.',
        icon: Icons.inventory_2_rounded,
      ),
      OrderStepInfo(
        key: 'ready',
        title: delivery ? 'Sẵn sàng giao' : 'Sẵn sàng nhận',
        description: delivery
            ? 'Đơn thuốc đã đóng gói và chờ nhân viên giao hàng.'
            : 'Bạn có thể đến chi nhánh đã chọn để nhận thuốc.',
        icon: Icons.task_alt_rounded,
      ),
      if (delivery)
        const OrderStepInfo(
          key: 'delivering',
          title: 'Đang giao hàng',
          description: 'Nhân viên giao hàng đang di chuyển tới địa chỉ nhận.',
          icon: Icons.delivery_dining_rounded,
        ),
      const OrderStepInfo(
        key: 'completed',
        title: 'Hoàn thành',
        description: 'Đơn thuốc đã được bàn giao thành công.',
        icon: Icons.verified_rounded,
      ),
    ];
  }

  static int currentStepIndex(String status, String receiveType) {
    if (status == 'cancelled') return -1;
    final order = receiveType == 'delivery' ? _deliveryOrder : _baseOrder;
    final normalized = status == 'processing' ? 'preparing' : status;
    final index = order.indexOf(normalized);
    return index < 0 ? 0 : index;
  }

  static String statusLabel(String status, String receiveType) {
    switch (status) {
      case 'pending':
        return 'Đang chờ xử lý';
      case 'preparing':
      case 'processing':
        return 'Đang chuẩn bị thuốc';
      case 'ready':
        return receiveType == 'delivery'
            ? 'Sẵn sàng giao hàng'
            : 'Sẵn sàng nhận thuốc';
      case 'delivering':
        return 'Đang giao hàng';
      case 'completed':
        return 'Đã hoàn thành';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
      case 'processing':
      case 'ready':
      case 'delivering':
        return primaryBlue;
      case 'completed':
        return primaryGreen;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String formatDateTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$hour:$minute - $day/$month/$year';
  }

  static DateTime? readDate(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static DateTime estimateStepTime(
    Map<String, dynamic> data,
    int stepIndex,
  ) {
    final createdAt = readDate(data, 'createdAt') ?? DateTime.now();
    final updatedAt = readDate(data, 'updatedAt');
    if (stepIndex <= 0) return createdAt;
    if (updatedAt != null && stepIndex >= currentStepIndex(
      (data['status'] ?? 'pending').toString(),
      (data['receiveType'] ?? 'delivery').toString(),
    )) {
      return updatedAt;
    }
    return createdAt.add(Duration(minutes: 15 * stepIndex));
  }

  static double readDouble(Map<String, dynamic> data, String key, double seed) {
    final value = data[key];
    if (value is num) return value.toDouble();
    return seed;
  }

  static double distanceKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    const radius = 6371.0;
    final dLat = _toRadians(toLat - fromLat);
    final dLng = _toRadians(toLng - fromLng);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(fromLat)) *
            cos(_toRadians(toLat)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return radius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
}
