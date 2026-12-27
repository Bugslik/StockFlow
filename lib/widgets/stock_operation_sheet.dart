import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import '../screens/product_history_screen.dart';
import 'product_form_sheet.dart';
import 'stock_operation_form.dart';

/// Slides the receive / ship form up from the bottom for one product.
///
/// After a successful operation the sheet closes and a short message
/// ("Принято 5 шт. · Кружка белая") appears at the bottom of the screen,
/// with a button that cancels the operation.
/// The stock in the list is already updated by then: the list listens to
/// the same store the form changes.
///
/// Opened [fromHistory] of the product, the form has no buttons that lead
/// to the history or to editing.
Future<void> showStockOperationSheet(
  BuildContext context, {
  required String sku,
  StockOperation initialOperation = StockOperation.receive,
  bool fromHistory = false,
}) {
  // Taken before the sheet opens: the sheet's own context is gone once
  // it closes, but the message must still be shown after that.
  final messenger = ScaffoldMessenger.of(context);
  final store = StockScope.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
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
          onHistory: fromHistory
              ? null
              : (product) {
                  Navigator.of(sheetContext).pop();
                  if (context.mounted) showProductHistory(context, product.sku);
                },
          onEdit: fromHistory
              ? null
              : (product) {
                  Navigator.of(sheetContext).pop();
                  if (context.mounted) showEditProductSheet(context, product);
                },
          onDone: (message) {
            Navigator.of(sheetContext).pop();
            // The operation that has just been made.
            final movement = store.history.first;
            _showMessage(
              messenger,
              message,
              action: SnackBarAction(
                label: 'Отменить',
                onPressed: () => _undo(messenger, store, movement),
              ),
            );
          },
        ),
      ),
    ),
  );
}

void _undo(
  ScaffoldMessengerState messenger,
  StockStore store,
  StockMovement movement,
) {
  try {
    store.undo(movement);
    _showMessage(
      messenger,
      'Операция отменена · ${movement.productName}, '
      'остаток ${movement.stockBefore} шт.',
    );
  } on StockException catch (e) {
    _showMessage(messenger, e.message);
  }
}

void _showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        // A message with a button would otherwise stay until it is closed.
        persist: false,
        duration: Duration(seconds: action == null ? 4 : 7),
        behavior: SnackBarBehavior.floating,
      ),
    );
}
