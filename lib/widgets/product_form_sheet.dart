import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../logic/quantity_input.dart';
import '../models/product.dart';

/// Slides up the form that adds a new product to the warehouse.
Future<void> showAddProductSheet(BuildContext context) =>
    _showSheet(context, null);

/// The same form for an existing product: change its SKU or name, or delete it.
Future<void> showEditProductSheet(BuildContext context, Product product) =>
    _showSheet(context, product);

Future<void> _showSheet(BuildContext context, Product? product) {
  // Taken before the sheet opens: its own context is gone once it closes.
  final messenger = ScaffoldMessenger.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => Padding(
      // Lifts the form above the on-screen keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ProductForm(
          product: product,
          onDone: (message) {
            Navigator.of(sheetContext).pop();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        ),
      ),
    ),
  );
}

/// SKU and name of a product, plus the starting stock if it is a new one.
class ProductForm extends StatefulWidget {
  const ProductForm({super.key, this.product, required this.onDone});

  /// The product to change, or null to add a new one.
  final Product? product;

  /// Gets a message such as "Добавлен товар · Кружка чёрная".
  final ValueChanged<String> onDone;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final _sku = TextEditingController(text: widget.product?.sku);
  late final _name = TextEditingController(text: widget.product?.name);
  final _qty = TextEditingController();

  /// Errors appear after the first press, then update as the user types.
  var _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _sku.dispose();
    _name.dispose();
    _qty.dispose();
    super.dispose();
  }

  /// Unlike an operation, the starting stock may be zero or left empty.
  static ({int? qty, String? error}) _parseStartQty(String text) {
    final input = text.trim();
    if (input.isEmpty || RegExp(r'^[+-]?0+$').hasMatch(input)) {
      return (qty: 0, error: null);
    }
    final parsed = parseQuantity(input);
    if (parsed.error == QuantityErrors.notPositive) {
      return (qty: null, error: 'Остаток не может быть меньше нуля');
    }
    return parsed;
  }

  void _submit(StockStore store) {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.always);
      return;
    }

    final product = widget.product;
    if (product == null) {
      store.addProduct(
        sku: _sku.text,
        name: _name.text,
        qty: _parseStartQty(_qty.text).qty!,
      );
      widget.onDone('Добавлен товар · ${_name.text.trim()}');
    } else {
      store.updateProduct(product.sku, sku: _sku.text, name: _name.text);
      widget.onDone('Изменения сохранены · ${_name.text.trim()}');
    }
  }

  /// Deleting cannot be undone, so ask first.
  Future<void> _confirmDelete(StockStore store, Product product) async {
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить товар?'),
        content: Text(
          product.isOutOfStock
              ? '«${product.name}» исчезнет из списка. Отменить это нельзя.'
              : '«${product.name}» исчезнет из списка, хотя на складе ещё '
                  '${product.qty} шт. Отменить это нельзя.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    store.deleteProduct(product.sku);
    widget.onDone('Удалён товар · ${product.name}');
  }

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);
    final theme = Theme.of(context);
    final product = widget.product;
    final isNew = product == null;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isNew ? 'Новый товар' : 'Изменить товар',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sku,
            autofocus: isNew,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: (text) => store.skuError(text!, editing: product?.sku),
            decoration: const InputDecoration(
              labelText: 'Артикул',
              hintText: 'Например, A-101',
              errorMaxLines: 3,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            textInputAction:
                isNew ? TextInputAction.next : TextInputAction.done,
            onFieldSubmitted: isNew ? null : (_) => _submit(store),
            validator: (text) => StockStore.nameError(text!),
            decoration: const InputDecoration(
              labelText: 'Название',
              border: OutlineInputBorder(),
            ),
          ),
          // Later the stock changes only through receive and ship,
          // so every change is in the history.
          if (isNew) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _qty,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: (text) => _parseStartQty(text!).error,
              onFieldSubmitted: (_) => _submit(store),
              decoration: const InputDecoration(
                labelText: 'Сколько сейчас на складе, шт.',
                hintText: '0',
                errorMaxLines: 3,
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _submit(store),
            icon: Icon(isNew ? Icons.add : Icons.check),
            label: Text(isNew ? 'Добавить товар' : 'Сохранить'),
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          if (product != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _confirmDelete(store, product),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Удалить товар'),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
