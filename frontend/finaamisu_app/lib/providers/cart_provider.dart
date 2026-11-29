
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => Map.unmodifiable(_items);

  int get totalItems {
    return _items.values.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  double get totalPrice {
    return _items.values.fold(
      0,
      (total, item) => total + item.subtotal,
    );
  }

  bool addItem(Product product) {
    if (product.stock <= 0) return false;

    if (_items.containsKey(product.id)) {
      final item = _items[product.id]!;

      if (item.quantity >= product.stock) {
        return false;
      }

      item.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }

    notifyListeners();
    return true;
  }

  void increaseQuantity(int productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity >= item.product.stock) return;

    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(int productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(productId);
    }

    notifyListeners();
  }

  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
