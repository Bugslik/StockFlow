import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/data/theme_settings.dart';
import 'package:stockflow/screens/home_screen.dart';
import 'package:stockflow/widgets/nav_bar.dart';

/// Light and dark theme: follows the device until the user chooses.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(HomeScreen))).brightness;

  testWidgets('follows the device at first', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(StockFlowApp(store: StockStore(products: [])));

    expect(shown(tester), Brightness.dark);
  });

  testWidgets('the theme chosen in the menu is applied', (tester) async {
    await tester.pumpWidget(StockFlowApp(store: StockStore(products: [])));
    expect(shown(tester), Brightness.light);

    await tester.tap(find.widgetWithText(NavTab, 'Обзор'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Тема'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();

    expect(shown(tester), Brightness.dark);
  });

  test('the choice is remembered; a broken value means "as on the device"',
      () async {
    await ThemeSettings().choose(ThemeMode.dark);
    final next = ThemeSettings();
    await next.load();
    expect(next.value, ThemeMode.dark);

    SharedPreferences.setMockInitialValues({'themeMode': 'pink'});
    final broken = ThemeSettings();
    await broken.load();
    expect(broken.value, ThemeMode.system);
  });
}
