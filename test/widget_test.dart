import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dummyjson_shop/main.dart';
import 'package:dummyjson_shop/providers/cart_provider.dart';
import 'package:dummyjson_shop/providers/product_provider.dart';
import 'package:dummyjson_shop/providers/theme_provider.dart';

void main() {
  testWidgets('shows the catalog empty state before products load', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CartProvider(preferences)),
          ChangeNotifierProvider(
            create: (_) => ThemeProvider(preferences, false),
          ),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
        ],
        child: const AppView(),
      ),
    );

    expect(find.text('Магазин DummyJSON'), findsOneWidget);
    expect(find.text('Товары не найдены'), findsOneWidget);
  });
}
