import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>((event, emit) {
      if (state.items.any((item) => item.id == event.product.id)) return;
      emit(CartState(items: [...state.items, event.product]));
    });

    on<RemoveProductEvent>((event, emit) {
      final items = state.items
          .where((item) => item.id != event.productId)
          .toList();
      emit(CartState(items: items));
    });

    on<ClearCartEvent>((event, emit) {
      emit(const CartState());
    });
  }
}
