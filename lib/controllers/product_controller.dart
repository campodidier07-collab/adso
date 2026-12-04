import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/product_model.dart';

class ProductController extends ChangeNotifier {
  List<Product> _products = [];

  List<Product> get products => _products;

  ProductController() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      _products = await DBHelper.instance.getProducts();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> addProduct(Product product) async {
    final id = await DBHelper.instance.insertProduct(product);
    if (id > 0) {
      await loadProducts();
      return true;
    }
    return false;
  }
}
