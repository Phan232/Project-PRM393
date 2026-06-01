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
}