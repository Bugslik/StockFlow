import 'package:flutter/material.dart';

import '../models/stock_operation.dart';
import 'product_form_sheet.dart';
import 'stock_operation_form.dart';

/// Slides the receive / ship form up from the bottom for one product.
///
/// After a successful operation the sheet closes and a short message
/// ("Принято 5 шт. · Кружка белая") appears at the bottom of the screen.
/// The stock in the list is already updated by then: the list listens to
/// the same store the form changes.
Future<void> showStockOperationSheet(
  BuildContext context, {
  required String sku,
  StockOperation initialOperation = StockOperation.receive,
}) {
  // Taken before the sheet opens: the sheet's own context is gone once
  // it closes, but the message must still be shown after that.
  final messenger = ScaffoldMessenger.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => Padding(
      // Lifts the form above the on-screen keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: StockOperationForm(
          sku: sku,
          initialOperation: initialOperation,
          autofocus: true,
          onEdit: (product) {
            Navigator.of(sheetContext).pop();
            if (context.mounted) showEditProductSheet(context, product);
          },
          onDone: (message) {
            Navigator.of(sheetContext).pop();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        ),
      ),
    ),
  );
}
