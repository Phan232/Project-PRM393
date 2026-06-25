import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MedicineActivityScreen extends StatelessWidget {
  const MedicineActivityScreen({
    super.key,
    required this.userId,
  });

  final String userId;

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(120)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Không tải được biểu đồ: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final orders = snapshot.data?.docs ?? [];
        final stats = _buildStats(orders);

        if (stats.totalQuantity == 0) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.insights_outlined,
                    size: 76,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có dữ liệu dùng thuốc',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sau khi đơn hoàn thành, lịch sử thuốc sẽ được cộng vào biểu đồ này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          );
        }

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
                  _StatBox(
                    label: 'Lượt dùng',
                    value: '${stats.totalQuantity}',
                    color: primaryGreen,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    label: 'Ngày có thuốc',
                    value: '${stats.activeDays}',
                    color: primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    label: 'Loại thuốc',
                    value: '${stats.medicineTotals.length}',
                    color: Colors.orange,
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
                  const Text(
                    'Tần suất sử dụng thuốc',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '18 tuần gần nhất, màu càng đậm là dùng càng nhiều.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _ActivityGrid(
                      dailyTotals: stats.dailyTotals,
                      maxValue: stats.maxDayQuantity,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Ít',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 6),
                      for (var level = 0; level < 5; level++) ...[
                        _LegendCell(level: level),
                        const SizedBox(width: 4),
                      ],
                      const SizedBox(width: 2),
                      Text(
                        'Nhiều',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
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
                  const Text(
                    'Thuốc dùng nhiều nhất',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  for (final entry in stats.topMedicines)
                    _MedicineUsageRow(
                      name: entry.key,
                      quantity: entry.value,
                      maxQuantity: stats.topMedicines.first.value,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  _MedicineStats _buildStats(List<QueryDocumentSnapshot> docs) {
    final dailyTotals = <DateTime, int>{};
    final medicineTotals = <String, int>{};
    var totalQuantity = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = (data['status'] ?? '').toString();
      if (status != 'completed') continue;

      final activityAt =
          data['completedAt'] ?? data['deliveredAt'] ?? data['createdAt'];
      if (activityAt is! Timestamp) continue;

      final day = DateTime(
        activityAt.toDate().year,
        activityAt.toDate().month,
        activityAt.toDate().day,
      );
      final medicines = data['medicines'] as List<dynamic>? ?? [];

      for (final item in medicines) {
        final map = Map<String, dynamic>.from(item as Map);
        final name = (map['name'] ?? 'Thuốc không tên').toString();
        final quantity = int.tryParse('${map['quantity'] ?? 1}') ?? 1;
        dailyTotals[day] = (dailyTotals[day] ?? 0) + quantity;
        medicineTotals[name] = (medicineTotals[name] ?? 0) + quantity;
        totalQuantity += quantity;
      }
    }

    final topMedicines = medicineTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _MedicineStats(
      dailyTotals: dailyTotals,
      medicineTotals: medicineTotals,
      topMedicines: topMedicines.take(5).toList(),
      totalQuantity: totalQuantity,
      activeDays: dailyTotals.length,
      maxDayQuantity: dailyTotals.values.isEmpty
          ? 0
          : dailyTotals.values.reduce((a, b) => a > b ? a : b),
    );
  }
}

class _ActivityGrid extends StatelessWidget {
  const _ActivityGrid({
    required this.dailyTotals,
    required this.maxValue,
  });

  final Map<DateTime, int> dailyTotals;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    final start = end.subtract(const Duration(days: 7 * 18 - 1));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _WeekdayLabels(),
        const SizedBox(width: 8),
        for (var week = 0; week < 18; week++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Column(
              children: [
                for (var day = 0; day < 7; day++)
                  _ActivityCell(
                    date: start.add(Duration(days: week * 7 + day)),
                    count: dailyTotals[
                            start.add(Duration(days: week * 7 + day))] ??
                        0,
                    maxValue: maxValue,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ActivityCell extends StatelessWidget {
  const _ActivityCell({
    required this.date,
    required this.count,
    required this.maxValue,
  });

  final DateTime date;
  final int count;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final level = _level(count, maxValue);
    return Tooltip(
      message: count == 0
          ? 'Không dùng thuốc ngày ${date.day}/${date.month}'
          : '$count lượt dùng thuốc ngày ${date.day}/${date.month}',
      child: Container(
        width: 13,
        height: 13,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: _activityColor(level),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class _LegendCell extends StatelessWidget {
  const _LegendCell({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: _activityColor(level),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _WeekdayLabels extends StatelessWidget {
  const _WeekdayLabels();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Label('T2'),
        _Label('T3'),
        _Label('T4'),
        _Label('T5'),
        _Label('T6'),
        _Label('T7'),
        _Label('CN'),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 17,
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
      ),
    );
  }
}

class _MedicineUsageRow extends StatelessWidget {
  const _MedicineUsageRow({
    required this.name,
    required this.quantity,
    required this.maxQuantity,
  });

  final String name;
  final int quantity;
  final int maxQuantity;

  @override
  Widget build(BuildContext context) {
    final ratio = maxQuantity == 0 ? 0.0 : quantity / maxQuantity;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '$quantity lượt',
                style: const TextStyle(
                  color: MedicineActivityScreen.primaryGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: const Color(0xFFEAF3FF),
              color: MedicineActivityScreen.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicineStats {
  const _MedicineStats({
    required this.dailyTotals,
    required this.medicineTotals,
    required this.topMedicines,
    required this.totalQuantity,
    required this.activeDays,
    required this.maxDayQuantity,
  });

  final Map<DateTime, int> dailyTotals;
  final Map<String, int> medicineTotals;
  final List<MapEntry<String, int>> topMedicines;
  final int totalQuantity;
  final int activeDays;
  final int maxDayQuantity;
}

int _level(int count, int maxValue) {
  if (count <= 0 || maxValue <= 0) return 0;
  final ratio = count / maxValue;
  if (ratio <= 0.25) return 1;
  if (ratio <= 0.5) return 2;
  if (ratio <= 0.75) return 3;
  return 4;
}

Color _activityColor(int level) {
  switch (level) {
    case 1:
      return const Color(0xFFB7E4C7);
    case 2:
      return const Color(0xFF74C69D);
    case 3:
      return const Color(0xFF2D6A4F);
    case 4:
      return const Color(0xFF1B4332);
    default:
      return const Color(0xFFE9EEF5);
  }
}
