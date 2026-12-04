import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

class CartController extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => {..._items};

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.subtotal;
    });
    return total;
  }

  void addItem(Product product) {
    if (product.id == null) return;
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id!,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity + 1,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id!,
        () => CartItem(product: product, quantity: 1),
      );
    }
    notifyListeners();
  }

  void removeSingleItem(int productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  Future<bool> checkout(User user) async {
    if (_items.isEmpty) return false;
    final order = OrderModel(
      userId: user.id ?? 0,
      clientName: user.name,
      total: totalAmount,
      date: DateTime.now().toIso8601String(),
    );
    final itemsList = _items.values.map((item) => {
      'product': item.product,
      'quantity': item.quantity,
    }).toList();

    final success = await DBHelper.instance.createOrder(order, itemsList);
    if (success) {
      clear();
      return true;
    }
    return false;
  }
}
