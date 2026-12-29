import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/logic/barcode.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/screens/scanner_screen.dart';
import 'package:stockflow/widgets/nav_bar.dart';

/// A camera that "sees" what the test tells it to.
class FakeCamera extends MobileScannerPlatform {
  FakeCamera({this.error});

  final MobileScannerErrorCode? error;
  final _barcodes = StreamController<BarcodeCapture?>.broadcast();
  bool isOn = false;

  void see(String code) => _barcodes.add(
        BarcodeCapture(barcodes: [Barcode(rawValue: code)]),
      );

  @override
  Stream<BarcodeCapture?> get barcodesStream => _barcodes.stream;
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<void> updateScanWindow(Rect? window) async {}

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    if (error != null) throw MobileScannerException(errorCode: error!);
    isOn = true;
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.unavailable,
      size: Size(640, 480),
    );
  }

  @override
  Future<void> stop() async => isOn = false;
  @override
  Future<void> dispose() async => isOn = false;
}

/// Barcodes of products: the store rules and the way from scan to form.
void main() {
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка', qty: 12, barcode: '4600000000017'),
      Product(sku: 'B-200', name: 'Футболка', qty: 0),
    ]);
  });

  test('UPC-A is the same with and without the zero in front', () {
    expect(normalizeBarcode(' 0036000291452 '), '036000291452');
    expect(normalizeBarcode('036000291452'), '036000291452');
    expect(normalizeBarcode('4600000000017'), '4600000000017');
    expect(normalizeBarcode('B-200'), 'B-200');
  });

  group('store', () {
    test('finds by barcode and by SKU on a label', () {
      expect(store.findByCode('4600000000017')!.sku, 'A-100');
      expect(store.findByCode('b-200')!.sku, 'B-200');
      expect(store.findByCode('4600000000000'), isNull);
      // Must not find a product that simply has no barcode.
      expect(store.findByCode(' '), isNull);
    });

    test('one barcode belongs to one product', () {
      expect(
        () => store.updateProduct('B-200',
            sku: 'B-200', name: 'Футболка', barcode: '4600000000017'),
        throwsA(isA<StockException>().having((e) => e.message, 'message',
            'Этот штрихкод уже у товара Кружка')),
      );
      expect(
        () => store.addProduct(
            sku: 'C', name: 'Новый', barcode: '4600000000017'),
        throwsA(isA<StockException>()),
      );

      // Its own barcode stays; an empty one takes it away.
      store.updateProduct('A-100',
          sku: 'A-100', name: 'Чашка', barcode: '4600000000017');
      store.updateProduct('A-100', sku: 'A-100', name: 'Чашка');
      expect(store.findBySku('A-100')!.barcode, '4600000000017');
      store.updateProduct('A-100', sku: 'A-100', name: 'Чашка', barcode: '');
      expect(store.findByCode('4600000000017'), isNull);
    });

    test('the barcode survives a restart and an operation', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final before = StockStore(storage: StockStorage());
      await before.load();
      before.updateProduct('B-200',
          sku: 'B-200', name: 'Футболка M', barcode: '4600000000024');
      before.receive('B-200', 3);
      await pumpEventQueue();

      final after = StockStore(storage: StockStorage());
      await after.load();
      expect(after.findByCode('4600000000024')!.qty, 3);
    });
  });

  group('screen', () {
    late FakeCamera camera;

    /// The scanner line never stops, so pumpAndSettle would wait forever.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await settle(tester);
    }

    Future<void> openScanner(
      WidgetTester tester, {
      MobileScannerErrorCode? error,
    }) async {
      camera = FakeCamera(error: error);
      MobileScannerPlatform.instance = camera;
      await tester.pumpWidget(StockFlowApp(store: store));
      await tap(tester, find.byTooltip('Сканировать штрихкод').hitTestable());
      expect(find.byType(ScannerScreen), findsOneWidget);
    }

    testWidgets('a known code opens its product and lets the camera go',
        (tester) async {
      await openScanner(tester);
      expect(camera.isOn, isTrue);

      // The camera sees the same label in several frames.
      camera.see('4600000000017');
      camera.see('4600000000017');
      await settle(tester);

      expect(find.byType(ScannerScreen), findsNothing);
      expect(find.text('Сейчас на складе: 12 шт.'), findsOneWidget);
      expect(camera.isOn, isFalse);
    });

    testWidgets('an unknown code is linked and works next time',
        (tester) async {
      await openScanner(tester);
      camera.see('4600000000024');
      await settle(tester);
      expect(find.text('Незнакомый код'), findsOneWidget);
      expect(find.text('4600000000024'), findsOneWidget);

      await tap(tester, find.text('Привязать к товару'));
      // The mug already has a barcode, so it is not offered.
      expect(find.text('Кружка').hitTestable(), findsNothing);
      await tap(tester, find.text('Футболка').hitTestable());

      expect(find.text('Сейчас на складе: 0 шт.'), findsOneWidget);
      expect(store.findByCode('4600000000024')!.sku, 'B-200');
    });

    testWidgets('an unknown code goes into a new product', (tester) async {
      await openScanner(tester);
      camera.see('0036000291452');
      await settle(tester);

      await tap(tester, find.text('Создать новый товар'));
      await tester.enterText(find.byType(TextFormField).at(0), 'C-1');
      await tester.enterText(find.byType(TextFormField).at(1), 'Салфетки');
      await tap(tester, find.text('Добавить товар'));

      expect(store.findBySku('C-1')!.barcode, '036000291452');
    });

    testWidgets('without a camera the code is typed by hand', (tester) async {
      await openScanner(tester, error: MobileScannerErrorCode.unsupported);
      expect(find.text('Камера не найдена'), findsOneWidget);

      await tap(tester, find.text('Ввести код вручную'));
      await tester.enterText(find.byType(TextField).hitTestable(), 'a-100');
      await tap(tester, find.text('Найти'));

      expect(find.text('Сейчас на складе: 12 шт.'), findsOneWidget);
    });

    testWidgets('scanning on the move tab keeps the chosen operation',
        (tester) async {
      camera = FakeCamera();
      MobileScannerPlatform.instance = camera;
      await tester.pumpWidget(StockFlowApp(store: store));
      await tap(tester, find.widgetWithText(NavTab, 'Приход/Расход'));
      await tap(tester, find.text('Расход').hitTestable());
      await tap(tester, find.byTooltip('Сканировать штрихкод'));
      camera.see('4600000000017');
      await settle(tester);

      expect(find.widgetWithText(FilledButton, 'Списать'), findsOneWidget);
    });

    testWidgets('going back changes nothing', (tester) async {
      await openScanner(tester);
      await tap(tester, find.byType(BackButton));

      expect(find.byType(ScannerScreen), findsNothing);
      expect(find.text('Незнакомый код'), findsNothing);
      expect(camera.isOn, isFalse);
    });
  });
}
