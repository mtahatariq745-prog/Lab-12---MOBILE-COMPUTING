import 'package:flutter/foundation.dart';

class Product {
  final String name;
  final double price;
  final String image; // asset path, e.g. assets/images/book.png
  const Product(this.name, this.price, this.image);
}

class CartModel extends ChangeNotifier {
  final List<Product> _items = [];

  List<Product> get items => List.unmodifiable(_items);

  int get count => _items.length;

  // Price of all items before any discount.
  double get subtotal => _items.fold(0.0, (s, p) => s + p.price);

  // Task 2: all discount rules live ONLY here, never in the widgets.
  // The bigger threshold is checked first so the smaller one cannot hide it.
  double get discountRate {
    final sum = subtotal;
    if (sum >= 200) return 0.20; // 20% off for orders of 200 or more
    if (sum > 100) return 0.10; // 10% off for orders over 100
    return 0.0;
  }

  // Money saved, shown on the cart page.
  double get discountAmount => subtotal * discountRate;

  // Final price the customer pays.
  double get total => subtotal - discountAmount;

  // Friendly hint for the cart page; the rule stays in the model.
  String? get discountHint {
    final sum = subtotal;
    if (sum == 0) return null;
    if (sum <= 100) {
      return 'Spend \$${(100.01 - sum).toStringAsFixed(2)} more to get 10% off';
    }
    if (sum < 200) {
      return 'Spend \$${(200 - sum).toStringAsFixed(2)} more to get 20% off';
    }
    return null;
  }

  void add(Product p) {
    _items.add(p);
    notifyListeners();
  }

  void remove(Product p) {
    _items.remove(p);
    notifyListeners();
  }
}
