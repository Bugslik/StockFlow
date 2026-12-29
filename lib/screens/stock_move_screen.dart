import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/stock_operation.dart';
import '../widgets/content_sheet.dart';
import '../widgets/product_tile.dart';
import '../widgets/search_field.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';

/// Tab 3: stock in / stock out.
///
/// The other way round from the products tab: first choose what to do
/// (receive or ship), then find the product. Tapping it opens the same form,
/// already switched to the chosen operation.
class StockMoveScreen extends StatefulWidget {
  const StockMoveScreen({
    super.key,
    required this.operation,
    required this.onOperationChanged,
  });

  final StockOperation operation;
  final ValueChanged<StockOperation> onOperationChanged;

  @override
  State<StockMoveScreen> createState() => _StockMoveScreenState();
}

class _StockMoveScreenState extends State<StockMoveScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);
    final found = store.search(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('Приход / Расход')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SegmentedButton<StockOperation>(
              style: SegmentedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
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
              selected: {widget.operation},
              onSelectionChanged: (selection) =>
                  widget.onOperationChanged(selection.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchField(
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
            child: Text(
              widget.operation == StockOperation.receive
                  ? 'Выберите товар, который пришёл на склад'
                  : 'Выберите товар, который уходит со склада',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: ContentSheet(
              child: found.isEmpty
                ? const StatusMessage(
                    icon: Icons.search_off,
                    title: 'Ничего не найдено',
                    description: 'Проверьте артикул или название.',
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(
                      top: 10,
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: found.length,
                    itemBuilder: (context, i) => ProductTile(
                      product: found[i],
                      onTap: () => showStockOperationSheet(
                        context,
                        sku: found[i].sku,
                        initialOperation: widget.operation,
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
