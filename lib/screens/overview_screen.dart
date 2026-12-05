import 'package:flutter/material.dart';

import '../widgets/status_message.dart';

/// Tab 4: warehouse at a glance — totals and what needs restocking.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Обзор склада')),
      body: const StatusMessage(
        icon: Icons.insights_outlined,
        title: 'Склад одним взглядом',
        description: 'Сколько всего товаров и единиц, что закончилось '
            'и что скоро нужно пополнить.',
      ),
    );
  }
}
