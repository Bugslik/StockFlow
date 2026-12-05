import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/screens/home_screen.dart';

void main() {
  testWidgets('App starts on the home screen', (tester) async {
    await tester.pumpWidget(const StockFlowApp());

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
