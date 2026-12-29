import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/product.dart';
import '../widgets/content_sheet.dart';
import '../widgets/product_tile.dart';
import '../widgets/search_field.dart';
import '../widgets/status_message.dart';

/// Lets the user choose the product to give a scanned barcode to.
/// Returns null if they went back.
Future<Product?> pickProductWithoutBarcode(BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<Product>(builder: (_) => const PickProductScreen()),
    );

/// Only products without a barcode: one that is already set is changed in the
/// product form, so it cannot be lost by a wrong tap here.
class PickProductScreen extends StatefulWidget {
  const PickProductScreen({super.key});

  @override
  State<PickProductScreen> createState() => _PickProductScreenState();
}

class _PickProductScreenState extends State<PickProductScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final p in StockScope.of(context).search(_query))
        if (p.barcode.isEmpty) p,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Чей это код?')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchField(
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ContentSheet(
              child: found.isEmpty
                ? const StatusMessage(
                    icon: Icons.search_off,
                    title: 'Ничего не найдено',
                    description: 'Здесь только товары без штрихкода.',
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
                      onTap: () => Navigator.of(context).pop(found[i]),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
