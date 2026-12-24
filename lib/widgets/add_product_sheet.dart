import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../logic/quantity_input.dart';

/// Slides up the form that adds a new product to the warehouse.
Future<void> showAddProductSheet(BuildContext context) {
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
        child: AddProductForm(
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

/// SKU, name and starting stock of a new product.
class AddProductForm extends StatefulWidget {
  const AddProductForm({super.key, required this.onDone});

  /// Gets a message such as "Добавлен товар · Кружка чёрная".
  final ValueChanged<String> onDone;

  @override
  State<AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<AddProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _sku = TextEditingController();
  final _name = TextEditingController();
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

    store.addProduct(
      sku: _sku.text,
      name: _name.text,
      qty: _parseStartQty(_qty.text).qty!,
    );
    widget.onDone('Добавлен товар · ${_name.text.trim()}');
  }

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Новый товар', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sku,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: (text) => store.skuError(text!),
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
            textInputAction: TextInputAction.next,
            validator: (text) => StockStore.nameError(text!),
            decoration: const InputDecoration(
              labelText: 'Название',
              border: OutlineInputBorder(),
            ),
          ),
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
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _submit(store),
            icon: const Icon(Icons.add),
            label: const Text('Добавить товар'),
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
        ],
      ),
    );
  }
}
