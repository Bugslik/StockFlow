import 'package:flutter/material.dart';

import '../widgets/coming_soon.dart';

/// Tab 1: list of products with their stock, search by SKU or name.
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Товары')),
      body: const ComingSoon(
        icon: Icons.inventory_2_outlined,
        title: 'Список товаров',
        description: 'Артикул, название и остаток каждого товара. '
            'Поиск по артикулу или названию.',
      ),
    );
  }
}
