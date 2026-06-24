import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/frontend/user/orders/delivery_tracking_screen.dart';
import 'package:shop_app/frontend/user/orders/order_flow_helpers.dart';

class OrderTimelineScreen extends StatelessWidget {
  const OrderTimelineScreen({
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
          'Tiến độ đơn hàng',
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
          final receiveType = (data['receiveType'] ?? 'delivery').toString();
          final steps = OrderFlowHelpers.stepsFor(receiveType);
          final currentIndex =
              OrderFlowHelpers.currentStepIndex(status, receiveType);
          final statusColor = OrderFlowHelpers.statusColor(status);

          return ListView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        status == 'cancelled'
                            ? Icons.cancel_outlined
                            : Icons.local_shipping_rounded,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            OrderFlowHelpers.statusLabel(status, receiveType),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '#$orderId',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (receiveType == 'delivery')
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeliveryTrackingScreen(
                            orderId: orderId,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.map_rounded),
                    label: const Text(
                      'Xem bản đồ giao hàng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OrderFlowHelpers.primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              if (receiveType == 'delivery') const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < steps.length; i++)
                      _TimelineStep(
                        step: steps[i],
                        isFirst: i == 0,
                        isLast: i == steps.length - 1,
                        isDone: status == 'completed' || i < currentIndex,
                        isCurrent: status != 'cancelled' && i == currentIndex,
                        isCancelled: status == 'cancelled',
                        time: OrderFlowHelpers.estimateStepTime(data, i),
                      ),
                    if (status == 'cancelled')
                      const _CancelledStep(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _OrderSummaryCard(data: data),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.step,
    required this.isFirst,
    required this.isLast,
    required this.isDone,
    required this.isCurrent,
    required this.isCancelled,
    required this.time,
  });

  final OrderStepInfo step;
  final bool isFirst;
  final bool isLast;
  final bool isDone;
  final bool isCurrent;
  final bool isCancelled;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final active = isDone || isCurrent;
    final color = isCancelled
        ? Colors.grey
        : active
            ? OrderFlowHelpers.primaryBlue
            : Colors.grey.shade300;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(
                    child: Container(width: 2, color: color.withValues(alpha: 0.45)),
                  )
                else
                  const Expanded(child: SizedBox()),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: active ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : step.icon,
                    color: active ? Colors.white : Colors.grey,
                    size: 16,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: color.withValues(alpha: 0.45)),
                  )
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      color: active ? const Color(0xFF111827) : Colors.grey,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(height: 6),
                    Text(
                      OrderFlowHelpers.formatDateTime(time),
                      style: const TextStyle(
                        color: OrderFlowHelpers.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledStep extends StatelessWidget {
  const _CancelledStep();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.cancel_outlined, color: Colors.red),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Đơn hàng đã bị hủy. Timeline dừng tại trạng thái hủy.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final receiveType = (data['receiveType'] ?? 'delivery').toString();
    final address = (data['address'] ?? '').toString();
    final branch = receiveType == 'pickup'
        ? (data['pickupPharmacyName'] ?? '').toString()
        : (data['fulfillmentPharmacyName'] ?? 'Long Châu Quận 1').toString();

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
            'Thông tin luồng xử lý',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _SummaryLine(
            icon: receiveType == 'pickup'
                ? Icons.storefront_rounded
                : Icons.delivery_dining_rounded,
            label: 'Hình thức',
            value: receiveType == 'pickup'
                ? 'Nhận tại hiệu thuốc'
                : 'Giao hàng tận nơi',
          ),
          _SummaryLine(
            icon: Icons.local_pharmacy_rounded,
            label: 'Chi nhánh',
            value: branch.isEmpty ? 'Đang cập nhật' : branch,
          ),
          _SummaryLine(
            icon: Icons.location_on_outlined,
            label: receiveType == 'pickup' ? 'Địa chỉ nhận' : 'Địa chỉ giao',
            value: address.isEmpty ? 'Đang cập nhật' : address,
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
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
            width: 78,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
