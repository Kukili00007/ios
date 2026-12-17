import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/theme_button.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          const ThemeButton(),
          if (cartProvider.items.isNotEmpty)
            IconButton(
              tooltip: 'Очистить корзину',
              onPressed: () async {
                await context.read<CartProvider>().clear();
              },
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: cartProvider.items.isEmpty
          ? _buildEmptyState(context)
          : _buildCartContents(context, cartProvider),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 56),
            const SizedBox(height: 12),
            const Text('Корзина пока пуста'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Вернуться в магазин'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContents(BuildContext context, CartProvider cartProvider) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cartProvider.items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final cartItem = cartProvider.items[index];
              return CartItemTile(
                cartItem: cartItem,
                onDecrease: () async {
                  await context.read<CartProvider>().decreaseQuantity(
                    cartItem.product.id,
                  );
                },
                onIncrease: () async {
                  await context.read<CartProvider>().addProduct(
                    cartItem.product,
                  );
                },
                onRemove: () async {
                  await context.read<CartProvider>().removeProduct(
                    cartItem.product.id,
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Количество товаров: ${cartProvider.totalItemCount}',
                      ),
                    ),
                    Text(
                      '\$${cartProvider.totalPrice.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Продолжить покупки'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
