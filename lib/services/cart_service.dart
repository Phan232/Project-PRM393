import '../models/cart_item.dart';

class CartService {
  static final CartService instance =
  CartService._internal();

  CartService._internal();

  final List<CartItem> items = [];

  void addItem(CartItem item) {
    int index = items.indexWhere(
          (e) => e.id == item.id,
    );

    if (index >= 0) {
      items[index].quantity++;
    } else {
      items.add(item);
    }
  }

  void removeItem(String id) {
    items.removeWhere(
          (e) => e.id == id,
    );
  }

  void increaseQuantity(String id) {
    final index = items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      items[index].quantity++;
    }
  }

  void decreaseQuantity(String id) {
    final index = items.indexWhere((e) => e.id == id);
    if (index < 0) return;

    if (items[index].quantity <= 1) {
      removeItem(id);
    } else {
      items[index].quantity--;
    }
  }

  void clear() {
    items.clear();
  }

  int get totalPrice {
    int total = 0;

    for (var item in items) {
      total += item.total;
    }

    return total;
  }

  // Tổng số lượng items trong giỏ
  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}
