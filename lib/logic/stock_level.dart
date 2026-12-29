import '../models/product.dart';

/// Stock is drawn as boxes on a shelf: four rows of two.
const maxBoxes = 8;

/// How many boxes to draw for [product]. The "Мало" threshold is the lowest
/// row, so one or two boxes always mean "running low" and more mean "enough".
/// Without a threshold the usual one is taken as the scale.
int boxesFor(Product product) {
  if (product.isOutOfStock) return 0;
  final threshold =
      product.lowStock > 0 ? product.lowStock : Product.defaultLowStock;
  return (product.qty * 2 / threshold).ceil().clamp(1, maxBoxes);
}
