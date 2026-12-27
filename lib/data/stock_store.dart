import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../logic/barcode.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import 'stock_storage.dart';

/// Holds the products and their stock while the app runs.
///
/// There is no real backend (the task allows a mock): the starting list
/// comes from assets/products.json, changes are kept on the device
/// by [StockStorage].
/// Screens listen to this store, so a change shows up on every tab at once.
class StockStore extends ChangeNotifier {
  /// [products] lets tests start with a ready list instead of the asset.
  /// Without a [storage] nothing is saved between launches.
  StockStore({List<Product>? products, this._storage})
      : _products = [...?products],
        _isLoaded = products != null;

  /// Older records are dropped, so the saved data does not grow forever.
  static const maxHistory = 1000;

  final StockStorage? _storage;
  List<Product> _products;
  bool _isLoaded;
  String? _error;
  final List<StockMovement> _history = [];

  List<Product> get products => List.unmodifiable(_products);

  /// The latest receives and ships, newest first.
  List<StockMovement> get history => List.unmodifiable(_history);

  /// Operations with one product, newest first.
  List<StockMovement> historyOf(String sku) =>
      _history.where((m) => m.sku == sku).toList();

  bool get isLoading => !_isLoaded && _error == null;
  String? get error => _error;

  /// Continues from the saved stock; on the first launch takes the mock list.
  Future<void> load() async {
    final saved = await _storage?.load();
    if (saved == null) return loadFromAsset();

    _products = saved.products;
    _history
      ..clear()
      ..addAll(saved.history);
    _isLoaded = true;
    notifyListeners();
  }

  /// Forgets everything saved and goes back to the starting list.
  Future<void> reset() async {
    await _storage?.clear();
    _history.clear();
    await loadFromAsset();
  }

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

  /// Products whose SKU, name or barcode contains [query], case-insensitive.
  /// An empty query returns everything.
  List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return _products
        .where((p) =>
            p.sku.toLowerCase().contains(q) ||
            p.name.toLowerCase().contains(q) ||
            p.barcode.toLowerCase().contains(q))
        .toList();
  }

  /// Products that ran out or are running low, the most urgent first:
  /// 10 left with a threshold of 50 is worse than 4 left with 5.
  List<Product> get productsToRestock {
    final result =
        _products.where((p) => p.isOutOfStock || p.isLowStock).toList();
    result.sort((a, b) {
      final order = _shareLeft(a).compareTo(_shareLeft(b));
      return order != 0 ? order : a.qty.compareTo(b.qty);
    });
    return result;
  }

  static double _shareLeft(Product p) =>
      p.isOutOfStock ? 0 : p.qty / p.lowStock;

  /// The product with this exact SKU, or null if there is none.
  Product? findBySku(String sku) {
    for (final p in _products) {
      if (p.sku == sku) return p;
    }
    return null;
  }

  /// The product with this scanned [code]: its barcode or, for labels made
  /// at the warehouse, its SKU. Null if there is none.
  Product? findByCode(String code) {
    final barcode = normalizeBarcode(code);
    if (barcode.isEmpty) return null;
    for (final p in _products) {
      if (p.barcode == barcode) return p;
    }
    for (final p in _products) {
      if (p.sku.toLowerCase() == barcode.toLowerCase()) return p;
    }
    return null;
  }

  /// Adds a new product to the top of the list. Its starting stock [qty]
  /// goes into the history as a receive.
  ///
  /// Throws [StockException] if the SKU is taken or a field is wrong.
  void addProduct({
    required String sku,
    required String name,
    int qty = 0,
    int lowStock = Product.defaultLowStock,
    String barcode = '',
  }) {
    final error = skuError(sku) ??
        nameError(name) ??
        _lowStockError(lowStock) ??
        barcodeError(barcode);
    if (error != null) throw StockException(error);
    if (qty < 0) {
      throw const StockException('Остаток не может быть меньше нуля');
    }

    final product = Product(
      sku: sku.trim(),
      name: name.trim(),
      qty: qty,
      lowStock: lowStock,
      barcode: normalizeBarcode(barcode),
    );
    _products.insert(0, product);
    if (qty > 0) _record(product, StockOperation.receive, qty);
    _saveAndNotify();
  }

  /// Gives the product [oldSku] a new SKU and name. The low stock threshold
  /// and the barcode change only if they are set; the stock stays the same.
  /// Its history moves to the new SKU, but keeps the names of the time.
  ///
  /// Throws [StockException] if the SKU is taken or a field is wrong.
  void updateProduct(
    String oldSku, {
    required String sku,
    required String name,
    int? lowStock,
    String? barcode,
  }) {
    final i = _indexOf(oldSku);
    final error = skuError(sku, editing: oldSku) ??
        nameError(name) ??
        _lowStockError(lowStock ?? 0) ??
        barcodeError(barcode ?? '', editing: oldSku);
    if (error != null) throw StockException(error);

    final newSku = sku.trim();
    _products[i] = _products[i].copyWith(
      sku: newSku,
      name: name.trim(),
      lowStock: lowStock,
      barcode: barcode == null ? null : normalizeBarcode(barcode),
    );
    for (var h = 0; h < _history.length; h++) {
      if (_history[h].sku == oldSku) _history[h] = _history[h].withSku(newSku);
    }
    _saveAndNotify();
  }

  /// Removes the product from the list; its history records stay.
  void deleteProduct(String sku) {
    _products.removeAt(_indexOf(sku));
    _saveAndNotify();
  }

  int _indexOf(String sku) {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i == -1) throw StockException('Товар с артикулом $sku не найден');
    return i;
  }

  /// Why a product cannot have this [sku], or null if it can.
  /// "a-100" and "A-100" count as the same SKU. When changing a product,
  /// pass its current SKU as [editing]: it does not clash with itself.
  String? skuError(String sku, {String? editing}) {
    final wanted = sku.trim().toLowerCase();
    if (wanted.isEmpty) return 'Введите артикул';
    for (final p in _products) {
      if (p.sku != editing && p.sku.toLowerCase() == wanted) {
        return 'Артикул ${p.sku} уже занят: ${p.name}';
      }
    }
    return null;
  }

  /// What is wrong with the product [name], or null if it is fine.
  static String? nameError(String name) =>
      name.trim().isEmpty ? 'Введите название' : null;

  /// Why a product cannot have this [barcode], or null if it can. It may be
  /// empty. [editing] is the SKU of the product being changed.
  String? barcodeError(String barcode, {String? editing}) {
    final wanted = normalizeBarcode(barcode);
    if (wanted.isEmpty) return null;
    for (final p in _products) {
      if (p.sku != editing && p.barcode == wanted) {
        return 'Этот штрихкод уже у товара ${p.name}';
      }
    }
    return null;
  }

  static String? _lowStockError(int lowStock) =>
      lowStock < 0 ? 'Порог не может быть меньше нуля' : null;

  /// Receiving: stock of [sku] grows by [qty].
  ///
  /// Throws [StockException] if [qty] is not above zero
  /// or the product does not exist.
  void receive(String sku, int qty) {
    final product = _requireProduct(sku, qty);
    _apply(product, StockOperation.receive, qty, product.qty + qty);
  }

  /// Shipping: stock of [sku] drops by [qty], never below zero.
  ///
  /// Throws [StockException] if [qty] is not above zero, the product does
  /// not exist, or there is less in stock than [qty].
  void ship(String sku, int qty) {
    final product = _requireProduct(sku, qty);
    if (qty > product.qty) {
      throw StockException(notEnoughMessage(qty, product.qty));
    }
    _apply(product, StockOperation.ship, qty, product.qty - qty);
  }

  /// Cancels the operation: the stock goes back, the record disappears.
  ///
  /// Throws [StockException] if it is not the latest one with its product:
  /// the stock before it would no longer match the later records.
  void undo(StockMovement movement) {
    final i = _products.indexWhere((p) => p.sku == movement.sku);
    final latest = historyOf(movement.sku).firstOrNull;
    if (i == -1 || !identical(latest, movement)) {
      throw const StockException('Эту операцию уже нельзя отменить');
    }

    _products[i] = _products[i].copyWith(qty: movement.stockBefore);
    _history.remove(movement);
    _saveAndNotify();
  }

  /// What the user sees when there is less in stock than they want to ship.
  /// Public so the form can warn before the button is even pressed.
  static String notEnoughMessage(int qty, int available) =>
      'Нельзя списать $qty шт. — на складе только $available шт.';

  /// Checks shared by [receive] and [ship]; returns the product to change.
  Product _requireProduct(String sku, int qty) {
    if (qty <= 0) {
      throw const StockException('Количество должно быть больше нуля');
    }
    final product = findBySku(sku);
    if (product == null) {
      throw StockException('Товар с артикулом $sku не найден');
    }
    return product;
  }

  /// Sets the new stock, writes the operation into the history
  /// and tells the screens to redraw.
  void _apply(
    Product product,
    StockOperation operation,
    int qty,
    int newStock,
  ) {
    final i = _indexOf(product.sku);
    _products[i] = product.copyWith(qty: newStock);
    _record(_products[i], operation, qty);
    _saveAndNotify();
  }

  /// Writes an operation into the history; [product] already has its new stock.
  void _record(Product product, StockOperation operation, int qty) {
    _history.insert(
      0, // newest first
      StockMovement(
        sku: product.sku,
        productName: product.name,
        operation: operation,
        qty: qty,
        stockAfter: product.qty,
        time: DateTime.now(),
      ),
    );
    if (_history.length > maxHistory) _history.removeLast();
  }

  void _saveAndNotify() {
    _storage?.save(_products, _history);
    notifyListeners();
  }
}

/// A receive or ship the store refused; [message] is shown to the user as is.
class StockException implements Exception {
  const StockException(this.message);

  final String message;

  @override
  String toString() => message;
}
