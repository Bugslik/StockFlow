import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../models/product.dart';
import '../widgets/product_tile.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';

/// Tab 1: list of products with their stock, search by SKU or name.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Товары')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Поиск по артикулу или названию',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Очистить',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody(store)),
        ],
      ),
    );
  }

  Widget _buildBody(StockStore store) {
    if (store.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (store.error != null) {
      return StatusMessage(
        icon: Icons.error_outline,
        title: 'Ошибка',
        description: store.error!,
      );
    }

    final found = store.search(_query);
    if (found.isEmpty) {
      return StatusMessage(
        icon: Icons.search_off,
        title: 'Ничего не найдено',
        description: _query.trim().isEmpty
            ? 'На складе пока нет товаров.'
            : 'Нет товаров с артикулом или названием «${_query.trim()}».',
      );
    }

    return Column(
      children: [
        _Summary(products: found),
        const _TableHeader(),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: found.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => ProductTile(
              product: found[i],
              onTap: () => showStockOperationSheet(context, sku: found[i].sku),
            ),
          ),
        ),
      ],
    );
  }
}

/// "12 товаров · 3 нет в наличии" above the table.
class _Summary extends StatelessWidget {
  const _Summary({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outOfStock = products.where((p) => p.isOutOfStock).length;

    final hintStyle = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Позиций: ${products.length}',
                style: theme.textTheme.bodyMedium,
              ),
              if (outOfStock > 0) ...[
                const SizedBox(width: 12),
                Icon(Icons.warning_amber_rounded,
                    size: 18, color: theme.colorScheme.error),
                const SizedBox(width: 4),
                Text(
                  'Нет в наличии: $outOfStock',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.touch_app_outlined,
                  size: 16, color: hintStyle?.color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Нажмите на товар, чтобы принять или списать',
                  style: hintStyle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Column titles of the products table.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Row(
        children: [
          Expanded(child: Text('Название / артикул', style: style)),
          Text('Остаток', style: style),
        ],
      ),
    );
  }
}
