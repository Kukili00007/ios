import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loadedProducts = await _service.fetchProducts();
      _products = List<Product>.unmodifiable(loadedProducts);
    } on SocketException {
      _errorMessage = 'Нет подключения к интернету. Проверьте соединение.';
    } catch (_) {
      _errorMessage = 'Не удалось загрузить товары. Попробуйте ещё раз.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
