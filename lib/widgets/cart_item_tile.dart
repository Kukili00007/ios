import 'package:flutter/material.dart';

import '../models/cart_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.cartItem,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  final CartItem cartItem;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = cartItem.product;
    final itemTotal = product.price * cartItem.quantity;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: product.thumbnail.isEmpty
                  ? const Icon(Icons.image_not_supported_outlined)
                  : Image.network(
                      product.thumbnail,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        onPressed: onRemove,
                        tooltip: 'Удалить товар',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  Text('\$${product.price.toStringAsFixed(2)} за штуку'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onDecrease,
                        tooltip: 'Уменьшить количество',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${cartItem.quantity}'),
                      IconButton(
                        onPressed: onIncrease,
                        tooltip: 'Увеличить количество',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Сумма: \$${itemTotal.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
