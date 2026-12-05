/// Reads what the user typed in the quantity field.
///
/// Returns the quantity, or a message explaining what is wrong — never both.
/// The quantity is always a whole number above zero and at most [maxQuantity].
({int? qty, String? error}) parseQuantity(String text) {
  final input = text.trim();

  if (input.isEmpty) {
    return (qty: null, error: QuantityErrors.empty);
  }

  // A fraction such as "2.5", "2,5" or "-0.5".
  if (RegExp(r'^[+-]?(\d+[.,]\d*|[.,]\d+)$').hasMatch(input)) {
    return (qty: null, error: QuantityErrors.notWhole);
  }

  // Anything else that is not a plain whole number: "abc", "5шт", "1 000".
  if (!RegExp(r'^[+-]?\d+$').hasMatch(input)) {
    return (qty: null, error: QuantityErrors.notNumber);
  }

  // Huge numbers are rejected before int.parse: on the web an int is a
  // JavaScript number and loses precision past 2^53.
  final significantDigits = input.replaceFirst(RegExp(r'^[+-]?0*'), '');
  if (significantDigits.length > 7) {
    return (
      qty: null,
      error: input.startsWith('-')
          ? QuantityErrors.notPositive
          : QuantityErrors.tooBig,
    );
  }

  final qty = int.parse(input);
  if (qty <= 0) {
    return (qty: null, error: QuantityErrors.notPositive);
  }
  if (qty > maxQuantity) {
    return (qty: null, error: QuantityErrors.tooBig);
  }
  return (qty: qty, error: null);
}

/// The most units one operation may move.
const int maxQuantity = 1000000;

/// Texts the user sees under the quantity field.
abstract final class QuantityErrors {
  static const empty = 'Введите количество';
  static const notNumber = 'Введите число, например 5';
  static const notWhole = 'Количество должно быть целым числом';
  static const notPositive = 'Количество должно быть больше нуля';
  static const tooBig = 'Слишком много: за раз не больше 1 000 000 шт.';
}
