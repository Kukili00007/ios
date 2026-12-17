import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final itemCount = context.watch<CartProvider>().totalItemCount;

    return IconButton(
      tooltip: 'Корзина',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: itemCount > 0,
        label: Text(itemCount > 99 ? '99+' : '$itemCount'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
