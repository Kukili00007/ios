import 'package:equatable/equatable.dart';

import '../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;

  const CartState({this.items = const []});

  double get totalPrice => items.fold(0, (sum, item) => sum + item.price);
  int get count => items.length;

  @override
  List<Object?> get props => [items];
}
