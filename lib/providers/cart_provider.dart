import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(this._preferences);

  static const String _cartKey = 'cart_items';

  final SharedPreferences _preferences;
  List<CartItem> _items = const [];

  List<CartItem> get items => _items;

  int get totalItemCount =>
      _items.fold(0, (total, item) => total + item.quantity);

  double get totalPrice => _items.fold(
    0.0,
    (total, item) => total + item.product.price * item.quantity,
  );

  bool containsProduct(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  Future<void> loadCart() async {
    final savedCart = _preferences.getString(_cartKey);
    if (savedCart == null || savedCart.isEmpty) return;

    try {
      final decodedCart = jsonDecode(savedCart) as List<dynamic>;
      final loadedItems = decodedCart
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList();
      _items = List<CartItem>.unmodifiable(loadedItems);
    } catch (_) {
      _items = const [];
    }

    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    if (containsProduct(product.id)) {
      _items = List<CartItem>.unmodifiable(
        _items.map((item) {
          if (item.product.id == product.id) {
            return CartItem(product: item.product, quantity: item.quantity + 1);
          }
          return item;
        }).toList(),
      );
    } else {
      _items = List<CartItem>.unmodifiable([
        ..._items,
        CartItem(product: product, quantity: 1),
      ]);
    }

    notifyListeners();
    await _saveCart();
  }

  Future<void> decreaseQuantity(int productId) async {
    final itemIndex = _items.indexWhere((item) => item.product.id == productId);
    if (itemIndex == -1) return;

    final currentItem = _items[itemIndex];
    if (currentItem.quantity == 1) {
      await removeProduct(productId);
      return;
    }

    _items = List<CartItem>.unmodifiable(
      _items.map((item) {
        if (item.product.id == productId) {
          return CartItem(product: item.product, quantity: item.quantity - 1);
        }
        return item;
      }).toList(),
    );
    notifyListeners();
    await _saveCart();
  }

  Future<void> removeProduct(int productId) async {
    if (!containsProduct(productId)) return;

    _items = List<CartItem>.unmodifiable(
      _items.where((item) => item.product.id != productId).toList(),
    );
    notifyListeners();
    await _saveCart();
  }

  Future<void> clear() async {
    _items = const [];
    notifyListeners();
    await _saveCart();
  }

  Future<void> _saveCart() async {
    final savedCart = jsonEncode(_items.map((item) => item.toJson()).toList());
    await _preferences.setString(_cartKey, savedCart);
  }
}
