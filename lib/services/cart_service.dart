import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartService {
  // Singleton pattern for globally shared cart
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final ValueNotifier<List<CartItemModel>> cartItems = ValueNotifier([]);

  List<CartItemModel> get items => cartItems.value;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryCharge => items.isEmpty ? 0.0 : 60.0;

  double get totalAmount => subtotal + deliveryCharge;

  void addToCart(ProductModel product, {int quantity = 1}) {
    final currentList = List<CartItemModel>.from(cartItems.value);
    int existingIndex = currentList.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      currentList[existingIndex].quantity += quantity;
    } else {
      currentList.add(CartItemModel(product: product, quantity: quantity));
    }
    cartItems.value = currentList;
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final currentList = List<CartItemModel>.from(cartItems.value);
    int existingIndex = currentList.indexWhere((item) => item.product.id == productId);
    if (existingIndex >= 0) {
      currentList[existingIndex].quantity = quantity;
      cartItems.value = currentList;
    }
  }

  void removeFromCart(String productId) {
    final currentList = List<CartItemModel>.from(cartItems.value);
    currentList.removeWhere((item) => item.product.id == productId);
    cartItems.value = currentList;
  }

  void clearCart() {
    cartItems.value = [];
  }
}
