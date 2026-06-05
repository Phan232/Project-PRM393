import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../cart/cart_screen.dart';
import '../order/edit_order_screen.dart';
import '../order/my_prescriptions_screen.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../utils/currency_formatter.dart';
import 'order_history_detail_screen.dart';

class HistoryTabsScreen extends StatefulWidget {
  const HistoryTabsScreen({super.key});

  @override
  State<HistoryTabsScreen> createState() => _HistoryTabsScreenState();
}

class _HistoryTabsScreenState extends State<HistoryTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: primaryBlue,
          title: const Text(
            "Lịch sử mua hàng",
            style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(
          child: Text("Vui lòng đăng nhập để xem lịch sử"),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: primaryBlue,
        title: const Text(
          "Lịch sử mua hàng",
          style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryBlue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryBlue,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: "Đang đặt"),
            Tab(text: "Giỏ hàng"),
            Tab(text: "Đã mua"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Đơn đang đặt (pending, preparing, ready)
          _OrdersInProgressTab(userId: user.uid),
          // Tab 2: Giỏ hàng
          _CartTab(),
          // Tab 3: Đơn đã mua (completed, cancelled)
          _CompletedOrdersTab(userId: user.uid),
        ],
      ),
    );
  }
}

// Tab 1: Đơn đang đặt
class _OrdersInProgressTab extends StatelessWidget {
  final String userId;

  const _OrdersInProgressTab({required this.userId});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  Color getStatusColor(String status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "preparing":
      case "ready":
        return primaryBlue;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case "pending":
        return "Đang chờ xử lý";
      case "preparing":
        return "Đang chuẩn bị";
      case "ready":
        return "Sẵn sàng nhận";
      default:
        return status;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "pending":
        return Icons.schedule_rounded;
      case "preparing":
        return Icons.inventory_2_rounded;
      case "ready":
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    print("=== ORDERS IN PROGRESS TAB ===");
    print("User ID: $userId");
    
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("orders")
          .where("userId", isEqualTo: userId)
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        print("Connection State: ${snapshot.connectionState}");
        print("Has Data: ${snapshot.hasData}");
        print("Has Error: ${snapshot.hasError}");
        if (snapshot.hasError) {
          print("Error: ${snapshot.error}");
        }
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 60, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  "Lỗi: ${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          );
        }

        final allOrders = snapshot.data?.docs ?? [];
        print("Total orders for user: ${allOrders.length}");
        
        for (var doc in allOrders) {
          final data = doc.data() as Map<String, dynamic>;
          print("Order ${doc.id}: status=${data['status']}, userId=${data['userId']}");
        }
        
        final orders = allOrders.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data["status"] ?? "";
          return ["pending", "preparing", "ready"].contains(status);
        }).toList();
        
        print("Filtered orders (in progress): ${orders.length}");

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  "Chưa có đơn đang xử lý",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final data = order.data() as Map<String, dynamic>;
            final status = data["status"] ?? "";
            final createdAt = data["createdAt"] as Timestamp?;

            return _OrderCard(
              orderId: order.id,
              status: status,
              totalPrice: data["totalPrice"] ?? 0,
              createdAt: createdAt,
              statusColor: getStatusColor(status),
              statusText: getStatusText(status),
              statusIcon: getStatusIcon(status),
              showBuyAgain: false,
            );
          },
        );
      },
    );
  }
}

// Tab 2: Giỏ hàng
class _CartTab extends StatelessWidget {
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return StreamBuilder<int>(
      stream: Stream.periodic(const Duration(milliseconds: 100))
          .map((_) => cart.items.length),
      builder: (context, snapshot) {
        if (cart.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  "Giỏ hàng trống",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Hãy thêm sản phẩm vào giỏ hàng",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5EAF3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.medication_rounded,
                            color: primaryGreen,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${item.price} đ",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.decreaseQuantity(item.id),
                              iconSize: 24,
                              color: primaryBlue,
                            ),
                            Text(
                              "${item.quantity}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.increaseQuantity(item.id),
                              iconSize: 24,
                              color: primaryBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Tổng cộng:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(cart.totalPrice),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Xem giỏ hàng đầy đủ",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// Tab 3: Đơn đã mua
class _CompletedOrdersTab extends StatelessWidget {
  final String userId;

  const _CompletedOrdersTab({required this.userId});

  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryGreen = Color(0xFF00B050);

  Color getStatusColor(String status) {
    switch (status) {
      case "completed":
        return primaryGreen;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case "completed":
        return "Đã hoàn thành";
      case "cancelled":
        return "Đã hủy";
      default:
        return status;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "completed":
        return Icons.task_alt_rounded;
      case "cancelled":
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("orders")
          .where("userId", isEqualTo: userId)
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allOrders = snapshot.data?.docs ?? [];
        final orders = allOrders.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data["status"] ?? "";
          return ["completed", "cancelled"].contains(status);
        }).toList();

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  "Chưa có đơn đã hoàn thành",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final data = order.data() as Map<String, dynamic>;
            final status = data["status"] ?? "";
            final createdAt = data["createdAt"] as Timestamp?;

            return _OrderCard(
              orderId: order.id,
              status: status,
              totalPrice: data["totalPrice"] ?? 0,
              createdAt: createdAt,
              statusColor: getStatusColor(status),
              statusText: getStatusText(status),
              statusIcon: getStatusIcon(status),
              showBuyAgain: true,
            );
          },
        );
      },
    );
  }
}

// Order Card Widget
class _OrderCard extends StatelessWidget {
  final String orderId;
  final String status;
  final int totalPrice;
  final Timestamp? createdAt;
  final Color statusColor;
  final String statusText;
  final IconData statusIcon;
  final bool showBuyAgain;

  const _OrderCard({
    required this.orderId,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    required this.statusColor,
    required this.statusText,
    required this.statusIcon,
    required this.showBuyAgain,
  });

  static const Color primaryGreen = Color(0xFF00B050);

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return "Vừa xong";
    } else if (diff.inHours < 1) {
      return "${diff.inMinutes} phút trước";
    } else if (diff.inDays < 1) {
      return "${diff.inHours} giờ trước";
    } else if (diff.inDays < 7) {
      return "${diff.inDays} ngày trước";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = createdAt != null ? _formatDate(createdAt!.toDate()) : "";

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (showBuyAgain) {
          // Đi đến màn hình chi tiết có nút mua lại
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderHistoryDetailScreen(orderId: orderId),
            ),
          );
        } else {
          // Đi đến màn hình xem QR
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MyPrescriptionsScreen(),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "#$orderId",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Edit button (chỉ hiện khi status == "pending")
                if (status == "pending")
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Color(0xFF0052CC),
                      size: 24,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditOrderScreen(
                            orderId: orderId,
                          ),
                        ),
                      );
                      // StreamBuilder tự động reload
                    },
                    tooltip: 'Chỉnh sửa đơn',
                  )
                else
                  Icon(
                    showBuyAgain
                        ? Icons.replay_rounded
                        : Icons.qr_code_2_rounded,
                    color: const Color(0xFF0052CC),
                    size: 28,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Colors.grey.shade200, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dateStr,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Text(
                  CurrencyFormatter.format(totalPrice),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
