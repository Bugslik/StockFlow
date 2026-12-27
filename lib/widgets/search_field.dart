import 'package:flutter/material.dart';

/// Rounded search box with a clear (×) button and, if [onScan] is set,
/// a button that opens the barcode scanner.
/// Reports every change of the text through [onChanged].
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.onChanged, this.onScan});

  final ValueChanged<String> onChanged;
  final VoidCallback? onScan;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (value) {
        setState(() {}); // show or hide the × button
        widget.onChanged(value);
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Артикул или название',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_controller.text.isNotEmpty)
              IconButton(
                tooltip: 'Очистить',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
            if (widget.onScan != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: IconButton(
                  tooltip: 'Сканировать штрихкод',
                  icon: const Icon(Icons.qr_code_scanner),
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: widget.onScan,
                ),
              ),
          ],
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
