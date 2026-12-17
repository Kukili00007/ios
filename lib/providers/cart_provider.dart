import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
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

  void addProduct(Product product) {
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
  }

  void decreaseQuantity(int productId) {
    final itemIndex = _items.indexWhere((item) => item.product.id == productId);
    if (itemIndex == -1) return;

    final currentItem = _items[itemIndex];
    if (currentItem.quantity == 1) {
      removeProduct(productId);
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
  }

  void removeProduct(int productId) {
    _items = List<CartItem>.unmodifiable(
      _items.where((item) => item.product.id != productId).toList(),
    );
    notifyListeners();
  }

  void clear() {
    _items = const [];
    notifyListeners();
  }
}
