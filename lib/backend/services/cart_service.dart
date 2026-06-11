import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/backend/models/cart_item.dart';
import 'package:shop_app/backend/services/local_storage_service.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();

  CartService._internal();

  factory CartService() {
    return _instance;
  }

  // For backward compatibility with existing code
  static CartService get instance {
    return _instance;
  }

  final List<CartItem> _items = [];
  final LocalStorageService _storage = LocalStorageService();
  bool _isLoaded = false;

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isLoaded => _isLoaded;

  // Initialize cart from local storage
  Future<void> initialize() async {
    if (_isLoaded) return;
    
    try {
      final savedItems = await _storage.getCart();
      _items.clear();
      _items.addAll(savedItems);
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing cart: $e');
      _isLoaded = true;
      notifyListeners();
    }
  }

  void addItem(CartItem item) {
    int index = _items.indexWhere((e) => e.id == item.id);

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(item);
    }
    
    _saveCart();
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    _saveCart();
    notifyListeners();
  }

  void increaseQuantity(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _items[index].quantity++;
      _saveCart();
      notifyListeners();
    }
  }

  void decreaseQuantity(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index < 0) return;

    if (_items[index].quantity <= 1) {
      removeItem(id);
    } else {
      _items[index].quantity--;
      _saveCart();
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    _storage.clearCart();
    notifyListeners();
  }

  int get totalPrice {
    int total = 0;
    for (var item in _items) {
      total += item.total;
    }
    return total;
  }

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  bool isEmpty() => _items.isEmpty;

  void _saveCart() {
    _storage.saveCart(_items);
  }
}
