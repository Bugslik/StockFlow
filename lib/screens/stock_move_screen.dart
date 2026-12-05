import 'package:flutter/material.dart';

import '../widgets/status_message.dart';

/// Tab 3: stock in / stock out — receive or ship a product.
class StockMoveScreen extends StatelessWidget {
  const StockMoveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Приход / Расход')),
      body: const StatusMessage(
        icon: Icons.swap_vert,
        title: 'Приёмка и списание',
        description: 'Выберите товар, введите количество и нажмите '
            '«Принять» или «Списать». Остаток обновится сразу.',
      ),
    );
  }
}
