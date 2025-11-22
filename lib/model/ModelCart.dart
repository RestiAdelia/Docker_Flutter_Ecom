import 'ModelProduct.dart';

class Cart {
  static final List<ModelProduct> _cartItems = [];

  static void addToCart(ModelProduct product) {
    if (product != null) {
      _cartItems.add(product);
    }
  }

  static void removeFromCart(ModelProduct product) {
    _cartItems.remove(product);
  }

  static List<ModelProduct> get cartItems => List.unmodifiable(_cartItems);

  static int get totalItems => _cartItems.length;

  static void clearCart() {
    _cartItems.clear();
  }

  static double get totalPrice {
    double sum = 0;
    for (var item in _cartItems) {
      sum += item.price ?? 0;
    }
    return sum;
  }
}
