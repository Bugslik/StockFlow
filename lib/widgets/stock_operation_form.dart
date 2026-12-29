import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../logic/quantity_input.dart';
import '../models/product.dart';
import '../models/stock_operation.dart';

/// Receive or ship one product: switch, quantity field with −/+, confirm.
///
/// Mistakes are explained under the field as the user types; nothing reaches
/// the store until the input is valid. On success the field is cleared and
/// [onDone] gets a message such as "Принято 5 шт. · Кружка белая".
class StockOperationForm extends StatefulWidget {
  const StockOperationForm({
    super.key,
    required this.sku,
    this.initialOperation = StockOperation.receive,
    this.autofocus = false,
    this.onDone,
    this.onEdit,
    this.onHistory,
  });

  final String sku;
  final StockOperation initialOperation;
  final bool autofocus;
  final ValueChanged<String>? onDone;

  /// Called by the pencil next to the name; no pencil if not set.
  final ValueChanged<Product>? onEdit;

  /// Called by the clock next to the pencil; no clock if not set.
  final ValueChanged<Product>? onHistory;

  @override
  State<StockOperationForm> createState() => _StockOperationFormState();
}

class _StockOperationFormState extends State<StockOperationForm> {
  final _qtyController = TextEditingController();
  late StockOperation _operation = widget.initialOperation;

  /// The empty-field error shows only after a press, not on an untouched form.
  bool _triedSubmit = false;

  /// A refusal from the store itself (should not happen after our checks).
  String? _storeError;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  /// What is wrong with the current input, or null if it can be applied.
  String? _inputError(Product product) {
    final text = _qtyController.text;
    if (text.trim().isEmpty && !_triedSubmit) return null;

    final parsed = parseQuantity(text);
    if (parsed.error != null) return parsed.error;
    if (_operation == StockOperation.ship && parsed.qty! > product.qty) {
      return StockStore.notEnoughMessage(parsed.qty!, product.qty);
    }
    return null;
  }

  void _step(int delta) {
    final current = parseQuantity(_qtyController.text).qty ?? 0;
    final next = (current + delta).clamp(1, maxQuantity);
    _qtyController.value = TextEditingValue(
      text: '$next',
      selection: TextSelection.collapsed(offset: '$next'.length),
    );
    setState(() => _storeError = null);
  }

  void _submit(StockStore store, Product product) {
    setState(() => _triedSubmit = true);
    if (_inputError(product) != null) return;

    final qty = parseQuantity(_qtyController.text).qty!;
    try {
      switch (_operation) {
        case StockOperation.receive:
          store.receive(product.sku, qty);
        case StockOperation.ship:
          store.ship(product.sku, qty);
      }
    } on StockException catch (e) {
      setState(() => _storeError = e.message);
      return;
    }

    _qtyController.clear();
    setState(() => _triedSubmit = false);
    widget.onDone?.call('${_operation.done} $qty шт. · ${product.name}');
  }

  static final _stepStyle = IconButton.styleFrom(
    fixedSize: const Size.square(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);
    final product = store.findBySku(widget.sku);
    if (product == null) {
      return Text('Товар с артикулом ${widget.sku} не найден');
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = _storeError ?? _inputError(product);
    final qty = parseQuantity(_qtyController.text).qty;
    final after = switch (_operation) {
      StockOperation.receive => product.qty + (qty ?? 0),
      StockOperation.ship => product.qty - (qty ?? 0),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    product.sku,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (widget.onHistory != null)
              IconButton(
                tooltip: 'История товара',
                icon: const Icon(Icons.history),
                onPressed: () => widget.onHistory!(product),
              ),
            if (widget.onEdit != null)
              IconButton(
                tooltip: 'Изменить товар',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => widget.onEdit!(product),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Сейчас на складе: ${product.qty} шт.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: product.isOutOfStock ? colors.error : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<StockOperation>(
          segments: const [
            ButtonSegment(
              value: StockOperation.receive,
              icon: Icon(Icons.add_circle_outline),
              label: Text('Приход'),
            ),
            ButtonSegment(
              value: StockOperation.ship,
              icon: Icon(Icons.remove_circle_outline),
              label: Text('Расход'),
            ),
          ],
          selected: {_operation},
          onSelectionChanged: (selection) => setState(() {
            _operation = selection.first;
            _storeError = null;
          }),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: IconButton.filledTonal(
                style: _stepStyle,
                tooltip: 'Меньше',
                icon: const Icon(Icons.remove),
                onPressed: () => _step(-1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _qtyController,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                textInputAction: TextInputAction.done,
                style: theme.textTheme.headlineSmall,
                onChanged: (_) => setState(() => _storeError = null),
                onSubmitted: (_) => _submit(store, product),
                decoration: InputDecoration(
                  labelText: 'Количество, шт.',
                  floatingLabelAlignment: FloatingLabelAlignment.center,
                  errorText: error,
                  errorMaxLines: 3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: IconButton.filledTonal(
                style: _stepStyle,
                tooltip: 'Больше',
                icon: const Icon(Icons.add),
                onPressed: () => _step(1),
              ),
            ),
          ],
        ),
        if (error == null && qty != null) ...[
          const SizedBox(height: 8),
          Text(
            'После операции: $after шт.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _submit(store, product),
          icon: Icon(_operation == StockOperation.receive
              ? Icons.add
              : Icons.remove),
          label: Text(_operation.action),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ],
    );
  }
}
