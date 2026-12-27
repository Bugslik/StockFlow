import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../logic/barcode.dart';
import '../theme.dart';
import '../widgets/status_message.dart';

/// Opens the camera and returns the first barcode it sees,
/// or null if the user went back.
Future<String?> showScanner(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<String>(builder: (_) => const ScannerScreen()),
    );

/// Camera with a frame. If there is no camera, or the label is damaged,
/// the code can be typed by hand.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  /// Codes found on goods and shelves. No DataMatrix on purpose: next to the
  /// usual barcode some goods have a "Честный знак" one, and it is different
  /// on every single item.
  final _camera = MobileScannerController(
    autoStart: false,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );

  /// The camera reports the same code many times; only the first one counts.
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // Our own copy (see web/zxing) instead of the one on a CDN.
      MobileScannerPlatform.instance
          .setBarcodeLibraryScriptUrl('zxing/reader.js');
    }
    WidgetsBinding.instance.addObserver(this);
    // Not earlier: starting tells the listeners at once, and they cannot be
    // rebuilt while the screen itself is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_camera.start());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera.dispose());
    super.dispose();
  }

  /// Lets go of the camera while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The question about the permission also makes the app inactive.
    if (!_camera.value.hasCameraPermission) return;
    if (state == AppLifecycleState.resumed) unawaited(_camera.start());
    if (state == AppLifecycleState.inactive) unawaited(_camera.stop());
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue?.trim() ?? '';
      if (code.isEmpty) continue;
      HapticFeedback.mediumImpact();
      _finish(code);
      return;
    }
  }

  void _finish(String code) {
    if (_isDone || !mounted) return;
    _isDone = true;
    Navigator.of(context).pop(normalizeBarcode(code));
  }

  Future<void> _typeByHand() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code != null) _finish(code);
  }

  @override
  Widget build(BuildContext context) {
    // Always dark: the screen is a camera picture.
    return Theme(
      data: buildTheme(Brightness.dark),
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Сканер'),
          actions: [_TorchButton(camera: _camera)],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _camera,
              onDetect: _onDetect,
              placeholderBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, error) => _CameraError(error.errorCode),
              overlayBuilder: (_, _) => const _Frame(),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: FilledButton.tonalIcon(
                    onPressed: _typeByHand,
                    icon: const Icon(Icons.keyboard_outlined),
                    label: const Text('Ввести код вручную'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Flashlight; hidden where there is none (front cameras, browsers).
class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.camera});

  final MobileScannerController camera;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: camera,
      builder: (_, state, _) {
        if (!state.isRunning || state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        final isOn = state.torchState == TorchState.on;
        return IconButton(
          tooltip: isOn ? 'Выключить фонарик' : 'Включить фонарик',
          icon: Icon(isOn ? Icons.flash_on : Icons.flash_off),
          onPressed: camera.toggleTorch,
        );
      },
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError(this.code);

  final MobileScannerErrorCode code;

  @override
  Widget build(BuildContext context) {
    final (title, description) = switch (code) {
      MobileScannerErrorCode.permissionDenied => (
          'Нет доступа к камере',
          'Разрешите камеру для StockFlow в настройках телефона или браузера.',
        ),
      MobileScannerErrorCode.unsupported => (
          'Камера не найдена',
          'Код можно ввести вручную.',
        ),
      _ => (
          'Камера не запустилась',
          'Закройте другие программы с камерой и попробуйте ещё раз '
              'или введите код вручную.',
        ),
    };
    return StatusMessage(
      icon: Icons.no_photography_outlined,
      title: title,
      description: description,
    );
  }
}

/// Everything around the frame is darker; a line runs up and down inside.
class _Frame extends StatefulWidget {
  const _Frame();

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> with SingleTickerProviderStateMixin {
  late final _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _line.value = 0.5;
    } else {
      _line.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _FramePainter(
        line: CurvedAnimation(parent: _line, curve: Curves.easeInOut),
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({required this.line, required this.color})
      : super(repaint: line);

  final Animation<double> line;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (size.width * 0.8).clamp(0.0, 360.0);
    final window = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.45),
      width: width,
      height: width * 0.6,
    );
    final frame = RRect.fromRectAndRadius(window, const Radius.circular(20));

    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(frame),
      Paint()..color = Colors.black54,
    );
    canvas.drawRRect(
      frame,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final y = window.top + 16 + (window.height - 32) * line.value;
    canvas.drawLine(
      Offset(window.left + 16, y),
      Offset(window.right - 16, y),
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.color != color;
}

/// Asks for the digits under the bars.
class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    if (code.isNotEmpty) Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Код товара'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          labelText: 'Штрихкод или артикул',
          helperText: 'Цифры под полосками',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Найти')),
      ],
    );
  }
}
