import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../logic/product_list.dart';
import '../models/product.dart';
import '../theme.dart';
import '../widgets/product_form_sheet.dart';
import '../widgets/product_tile.dart';
import '../widgets/scan_product.dart';
import '../widgets/search_field.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';

/// Tab 1: list of products with their stock. It can be searched by SKU or
/// name, filtered by stock level and sorted.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _query = '';
  StockFilter _filter = StockFilter.all;
  ProductSort _sort = ProductSort.initial;

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Товары'),
        actions: [
          if (!store.isLoading && store.error == null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: FilledButton.tonalIcon(
                onPressed: () => showAddProductSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              onChanged: (value) => setState(() => _query = value),
              onScan: store.isLoading || store.error != null
                  ? null
                  : () => scanProduct(context),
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

    final shown = _sort.apply(_filter.apply(found));

    return Column(
      children: [
        _FilterChips(
          products: found,
          selected: _filter,
          onSelected: (filter) => setState(() => _filter = filter),
        ),
        const _Hint(),
        _TableHeader(
          sort: _sort,
          onSortChanged: (sort) => setState(() => _sort = sort),
        ),
        const Divider(height: 1),
        Expanded(
          child: shown.isEmpty
              ? _nothingInFilter()
              : ListView.separated(
                  // Another filter or order starts from the top of the list.
                  key: ValueKey((_filter, _sort)),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => ProductTile(
                    product: shown[i],
                    onTap: () =>
                        showStockOperationSheet(context, sku: shown[i].sku),
                  ),
                ),
        ),
      ],
    );
  }

  /// The search found something, but none of it is in the chosen filter.
  Widget _nothingInFilter() {
    final where = _query.trim().isEmpty ? '' : ' среди найденных';
    return StatusMessage(
      icon: Icons.check_circle_outline,
      title: 'Здесь пусто',
      description: _filter == StockFilter.low
          ? 'Заканчивающихся товаров$where нет.'
          : 'Закончившихся товаров$where нет.',
    );
  }
}

/// "Все 12 · Мало 2 · Закончились 3": how many there are and a filter at once.
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.products,
    required this.selected,
    required this.onSelected,
  });

  final List<Product> products;
  final StockFilter selected;
  final ValueChanged<StockFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Scrolls sideways if the chips do not fit on a narrow phone.
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final filter in StockFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  showCheckmark: false,
                  labelPadding: EdgeInsets.only(
                    left: filter == StockFilter.all ? 6 : 2,
                    right: 6,
                  ),
                  avatar: switch (filter) {
                    StockFilter.all => null,
                    StockFilter.low => _dot(colors.amber),
                    StockFilter.outOfStock => _dot(colors.error),
                  },
                  label: Text(
                    '${filter.label} ${filter.apply(products).length}',
                  ),
                  selected: filter == selected,
                  onSelected: (_) => onSelected(filter),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color) => Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          Icon(Icons.touch_app_outlined, size: 16, color: style?.color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Нажмите на товар, чтобы принять или списать',
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// The order of the list, which can be changed, and the title of the numbers.
class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.sort, required this.onSortChanged});

  final ProductSort sort;
  final ValueChanged<ProductSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = Theme.of(context)
        .textTheme
        .labelLarge
        ?.copyWith(color: colors.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 16),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: PopupMenuButton<ProductSort>(
                tooltip: 'Сортировка',
                initialValue: sort,
                onSelected: onSortChanged,
                borderRadius: BorderRadius.circular(8),
                itemBuilder: (_) => [
                  for (final option in ProductSort.values)
                    PopupMenuItem(value: option, child: Text(option.label)),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_vert, size: 18, color: colors.primary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            sort.label,
                            style: style?.copyWith(color: colors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text('Остаток', style: style),
        ],
      ),
    );
  }
}
