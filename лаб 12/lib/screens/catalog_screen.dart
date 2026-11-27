import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart_bloc.dart';
import '../blocs/cart_event.dart';
import '../blocs/cart_state.dart';
import '../models/product.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatelessWidget {
  final String username;

  const CatalogScreen({super.key, required this.username});

  static const List<Product> products = [
    Product(id: 'p1', name: 'Canvas Backpack', price: 28, icon: Icons.backpack),
    Product(id: 'p2', name: 'Desk Lamp', price: 19.5, icon: Icons.light),
    Product(id: 'p3', name: 'Coffee Mug', price: 8, icon: Icons.coffee),
    Product(id: 'p4', name: 'Wireless Mouse', price: 24, icon: Icons.mouse),
    Product(id: 'p5', name: 'Notebook Set', price: 6.5, icon: Icons.menu_book),
    Product(id: 'p6', name: 'Water Bottle', price: 12, icon: Icons.water_drop),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, $username'),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) => IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              icon: Badge(
                isLabelVisible: state.count > 0,
                label: Text('${state.count}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            child: ListTile(
              leading: Icon(product.icon, color: Colors.deepOrange),
              title: Text(product.name),
              subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
              trailing: FilledButton.tonal(
                onPressed: () =>
                    context.read<CartBloc>().add(AddProductEvent(product)),
                child: const Text('Add'),
              ),
            ),
          );
        },
      ),
    );
  }
}
