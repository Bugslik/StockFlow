import 'package:flutter/material.dart';

import '../widgets/coming_soon.dart';

/// Tab 4: warehouse at a glance — totals and what needs restocking.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Обзор склада')),
      body: const ComingSoon(
        icon: Icons.insights_outlined,
        title: 'Склад одним взглядом',
        description: 'Сколько всего товаров и единиц, что закончилось '
            'и что скоро нужно пополнить.',
      ),
    );
  }
}
