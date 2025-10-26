import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';

class CartItem {
  final MenuItem menuItem;
  final String size;
  final List<AddOn> selectedAddOns;
  int quantity;

  CartItem({
    required this.menuItem,
    required this.size,
    required this.selectedAddOns,
    this.quantity = 1,
  });

  double get totalPrice {
    double basePrice = menuItem.price;
    double addOnsPrice = selectedAddOns.fold(0, (sum, addOn) => sum + addOn.price);
    return (basePrice + addOnsPrice) * quantity;
  }
}

class CartProvider with ChangeNotifier {
  List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => _cartItems;

  double get subtotal => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => 2.0;
  double get taxes => subtotal * 0.1;
  double get total => subtotal + deliveryFee + taxes;

  void addToCart(CartItem cartItem) {
    _cartItems.add(cartItem);
    notifyListeners();
  }

  void removeFromCart(int index) {
    _cartItems.removeAt(index);
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) {
    _cartItems[index].quantity = newQuantity;
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}