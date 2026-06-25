import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/shared/utils/currency_formatter.dart';
import 'package:shop_app/frontend/shared/utils/notification_helper.dart';

class EditOrderScreen extends StatefulWidget {
  const EditOrderScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  static const Color primaryGreen = Color(0xFF00B050);
  static const Color primaryBlue = Color(0xFF0052CC);

  bool _loading = false;
  List<Map<String, dynamic>> _medicines = [];
  String _status = '';

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final doc = await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .get();

    if (!mounted) return;

    if (!doc.exists) {
      Navigator.pop(context);
      return;
    }

    final data = doc.data()!;
    setState(() {
      _status = data['status'] ?? 'pending';
      _medicines = List<Map<String, dynamic>>.from(data['medicines'] ?? []);
    });
  }

  bool get _canEdit => _status == 'pending';

  Future<void> _removeMedicine(int index) async {
    if (_medicines.length <= 1) {
      NotificationHelper.warning(
        context,
        'Đơn hàng phải có ít nhất 1 loại thuốc',
      );
      return;
    }

    setState(() {
      _medicines.removeAt(index);
    });

    NotificationHelper.success(context, 'Đã xóa thuốc khỏi đơn');
  }

  Future<void> _addMedicineFromCart() async {
    if (CartService().items.isEmpty) {
      NotificationHelper.warning(
        context,
        'Giỏ hàng trống. Vui lòng thêm thuốc vào giỏ trước',
      );
      return;
    }

    final addedCount = CartService().items.length;

    // Thêm thuốc từ giỏ hàng vào đơn
    for (final item in CartService().items) {
      // Kiểm tra xem thuốc đã có trong đơn chưa
      final existingIndex = _medicines.indexWhere(
        (m) => m['medicineId'] == item.id,
      );

      if (existingIndex >= 0) {
        // Tăng số lượng
        setState(() {
          _medicines[existingIndex]['quantity'] += item.quantity;
        });
      } else {
        // Thêm mới
        setState(() {
          _medicines.add({
            'medicineId': item.id,
            'name': item.name,
            'price': item.price,
            'quantity': item.quantity,
          });
        });
      }
    }

    // Clear giỏ hàng
    CartService().clear();

    NotificationHelper.success(
      context,
      'Đã thêm $addedCount loại thuốc vào đơn',
    );
  }

  Future<void> _updateQuantity(int index, int change) async {
    final newQuantity = (_medicines[index]['quantity'] ?? 1) + change;

    if (newQuantity <= 0) {
      _removeMedicine(index);
      return;
    }

    setState(() {
      _medicines[index]['quantity'] = newQuantity;
    });
  }

  Future<void> _saveOrder() async {
    if (_medicines.isEmpty) {
      NotificationHelper.error(context, 'Đơn hàng phải có ít nhất 1 loại thuốc');
      return;
    }

    setState(() => _loading = true);

    try {
      // Tính tổng tiền
      int totalPrice = 0;
      for (final medicine in _medicines) {
        final price = medicine['price'] ?? 0;
        final quantity = medicine['quantity'] ?? 1;
        final priceInt = price is int ? price : (price as num).toInt();
        final quantityInt = quantity is int ? quantity : (quantity as num).toInt();
        totalPrice += priceInt * quantityInt;
      }

      // Update Firestore
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update({
        'medicines': _medicines,
        'totalPrice': totalPrice,
        'updatedAt': Timestamp.now(),
      });

      if (!mounted) return;

      NotificationHelper.success(context, 'Đã cập nhật đơn hàng thành công');
      
      // Delay để user thấy thông báo
      await Future.delayed(const Duration(milliseconds: 800));
      
      if (!mounted) return;
      Navigator.pop(context, true); // true = đã cập nhật
    } catch (e) {
      if (!mounted) return;
      NotificationHelper.error(context, 'Lỗi: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _deleteOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa đơn hàng này không?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);

    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .delete();

      if (!mounted) return;

      NotificationHelper.success(context, 'Đã xóa đơn hàng');
      
      await Future.delayed(const Duration(milliseconds: 800));
      
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      NotificationHelper.error(context, 'Lỗi: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
          'Chỉnh sửa đơn hàng',
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Status warning
          if (!_canEdit)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.orange.shade100,
              child: Row(
                children: [
                  Icon(Icons.lock, color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Đơn hàng đang được xử lý. Không thể chỉnh sửa.',
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // List medicines
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _medicines.length,
              itemBuilder: (context, index) {
                final medicine = _medicines[index];
                return _MedicineEditCard(
                  medicine: medicine,
                  canEdit: _canEdit,
                  onIncrease: () => _updateQuantity(index, 1),
                  onDecrease: () => _updateQuantity(index, -1),
                  onRemove: () => _removeMedicine(index),
                );
              },
            ),
          ),

          // Bottom actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng tiền:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(
                        _medicines.fold<int>(
                          0,
                          (total, m) {
                            final price = m['price'] ?? 0;
                            final quantity = m['quantity'] ?? 1;
                            final priceInt = price is int ? price : (price as num).toInt();
                            final quantityInt = quantity is int ? quantity : (quantity as num).toInt();
                            return total + (priceInt * quantityInt);
                          },
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Buttons
                if (_canEdit) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _loading ? null : _addMedicineFromCart,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Thêm từ giỏ'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: primaryBlue),
                            foregroundColor: primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _saveOrder,
                          icon: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: const Text('Lưu'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _deleteOrder,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Xóa đơn hàng'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Colors.red),
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicineEditCard extends StatelessWidget {
  const _MedicineEditCard({
    required this.medicine,
    required this.canEdit,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  final Map<String, dynamic> medicine;
  final bool canEdit;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.medication_rounded,
              color: Color(0xFF00B050),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine['name'] ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.format(medicine['price'] ?? 0),
                  style: const TextStyle(
                    color: Color(0xFF00B050),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (canEdit) ...[
            const SizedBox(width: 8),
            // Quantity controls
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onDecrease,
                    icon: const Icon(Icons.remove, size: 18),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${medicine['quantity'] ?? 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onIncrease,
                    icon: const Icon(Icons.add, size: 18),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'x${medicine['quantity'] ?? 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

