import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';

/// Keeps the stock and the history on the device between launches:
/// localStorage in the browser, app preferences on Android and iOS.
class StockStorage {
  static const _key = 'stock';

  /// What was saved last time, or null if there is nothing (or it is broken).
  Future<({List<Product> products, List<StockMovement> history})?>
      load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;

      final data = jsonDecode(raw) as Map<String, dynamic>;
      return (
        products: [
          for (final item in data['products'] as List<dynamic>)
            Product.fromJson(item as Map<String, dynamic>),
        ],
        history: [
          for (final item in data['history'] as List<dynamic>)
            StockMovement.fromJson(item as Map<String, dynamic>),
        ],
      );
    } catch (e) {
      debugPrint('Could not read the saved stock: $e');
      return null;
    }
  }

  /// Products and history go under one key, so they never get out of step.
  Future<void> save(
    List<Product> products,
    List<StockMovement> history,
  ) async {
    // Encoded before the first await: the lists may change while we wait.
    final raw = jsonEncode({
      'products': [for (final p in products) p.toJson()],
      'history': [for (final m in history) m.toJson()],
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, raw);
    } catch (e) {
      debugPrint('Could not save the stock: $e');
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      debugPrint('Could not clear the saved stock: $e');
    }
  }
}
