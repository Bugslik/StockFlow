import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';

/// Holds the products and their stock while the app runs.
///
/// There is no real backend (the task allows a mock): the starting list
/// comes from assets/products.json, and changes live in memory.
/// Screens listen to this store, so a change shows up on every tab at once.
class StockStore extends ChangeNotifier {
  /// [products] lets tests start with a ready list instead of the asset.
  StockStore({List<Product>? products})
      : _products = [...?products],
        _isLoaded = products != null;

  List<Product> _products;
  bool _isLoaded;
  String? _error;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => !_isLoaded && _error == null;
  String? get error => _error;

  Future<void> loadFromAsset([String path = 'assets/products.json']) async {
    try {
      final raw = await rootBundle.loadString(path);
      final items = jsonDecode(raw) as List<dynamic>;
      _products = [
        for (final item in items) Product.fromJson(item as Map<String, dynamic>),
      ];
      _isLoaded = true;
      _error = null;
    } catch (e) {
      debugPrint('Could not load $path: $e');
      _error = 'Не удалось загрузить список товаров';
    }
    notifyListeners();
  }

  /// Products whose SKU or name contains [query], case-insensitive.
  /// An empty query returns everything.
  List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return _products
        .where((p) =>
            p.sku.toLowerCase().contains(q) || p.name.toLowerCase().contains(q))
        .toList();
  }
}
