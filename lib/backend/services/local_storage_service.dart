import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:shop_app/backend/models/cart_item.dart';

class LocalStorageService {
  static const String _cartKey = 'shop_app_cart';
  static const String _userPreferencesKey = 'shop_app_user_preferences';

  static final LocalStorageService _instance = LocalStorageService._internal();

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  /// Cart Methods
  Future<void> saveCart(List<CartItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(
        items.map((item) => {
          'id': item.id,
          'name': item.name,
          'price': item.price,
          'quantity': item.quantity,
        }).toList(),
      );
      await prefs.setString(_cartKey, cartJson);
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  Future<List<CartItem>> getCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);
      
      if (cartJson == null) {
        return [];
      }

      final cartData = jsonDecode(cartJson) as List;
      return cartData.map((item) {
        return CartItem(
          id: item['id'],
          name: item['name'],
          price: item['price'],
          quantity: item['quantity'],
        );
      }).toList();
    } catch (e) {
      print('Error loading cart: $e');
      return [];
    }
  }

  Future<void> clearCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cartKey);
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }

  /// User Preferences
  Future<void> setUserPreference(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is String) {
        await prefs.setString('$_userPreferencesKey:$key', value);
      } else if (value is int) {
        await prefs.setInt('$_userPreferencesKey:$key', value);
      } else if (value is double) {
        await prefs.setDouble('$_userPreferencesKey:$key', value);
      } else if (value is bool) {
        await prefs.setBool('$_userPreferencesKey:$key', value);
      }
    } catch (e) {
      print('Error setting preference: $e');
    }
  }

  Future<dynamic> getUserPreference(String key, {dynamic defaultValue}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.get('$_userPreferencesKey:$key') ?? defaultValue;
    } catch (e) {
      print('Error getting preference: $e');
      return defaultValue;
    }
  }

  Future<void> removeUserPreference(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_userPreferencesKey:$key');
    } catch (e) {
      print('Error removing preference: $e');
    }
  }

  Future<void> clearAllPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (String key in keys) {
        if (key.startsWith(_userPreferencesKey)) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      print('Error clearing preferences: $e');
    }
  }
}
