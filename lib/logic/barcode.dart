/// Brings a scanned or typed code to one form, so it can be compared.
///
/// American UPC-A codes have 12 digits, but some phones report them as
/// EAN-13 with a zero in front: without this, a product linked on one phone
/// would not be found on another.
String normalizeBarcode(String code) {
  final trimmed = code.trim();
  return RegExp(r'^0\d{12}$').hasMatch(trimmed)
      ? trimmed.substring(1)
      : trimmed;
}
