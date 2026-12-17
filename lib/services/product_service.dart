import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductService {
  static final Uri _productsUri = Uri.parse('https://dummyjson.com/products');

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(_productsUri);

    if (response.statusCode != 200) {
      throw Exception('Сервер вернул ошибку ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final productList = data['products'] as List<dynamic>;

    return productList
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
