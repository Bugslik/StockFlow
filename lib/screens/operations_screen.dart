import 'package:flutter/material.dart';

import '../widgets/status_message.dart';

/// Tab 2: latest stock movements (what was received or shipped, and when).
class OperationsScreen extends StatelessWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Операции')),
      body: const StatusMessage(
        icon: Icons.history,
        title: 'Последние операции',
        description: 'Что и сколько приняли или списали, и когда.',
      ),
    );
  }
}
