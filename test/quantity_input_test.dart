import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/logic/quantity_input.dart';

void main() {
  void expectQty(String text, int qty) {
    final result = parseQuantity(text);
    expect(result.qty, qty, reason: '"$text"');
    expect(result.error, isNull, reason: '"$text"');
  }

  void expectError(String text, String error) {
    final result = parseQuantity(text);
    expect(result.qty, isNull, reason: '"$text"');
    expect(result.error, error, reason: '"$text"');
  }

  test('a whole number above zero is accepted', () {
    expectQty('5', 5);
    expectQty('1', 1);
    expectQty(' 12 ', 12);
    expectQty('007', 7);
    expectQty('+3', 3);
    expectQty('1000000', 1000000);
  });

  test('empty field', () {
    expectError('', QuantityErrors.empty);
    expectError('   ', QuantityErrors.empty);
  });

  test('zero', () {
    expectError('0', QuantityErrors.notPositive);
    expectError('000', QuantityErrors.notPositive);
    expectError('-0', QuantityErrors.notPositive);
  });

  test('negative number', () {
    expectError('-3', QuantityErrors.notPositive);
    expectError('-100000000000', QuantityErrors.notPositive);
  });

  test('fraction, with a dot or a comma', () {
    expectError('2.5', QuantityErrors.notWhole);
    expectError('2,5', QuantityErrors.notWhole);
    expectError('0.5', QuantityErrors.notWhole);
    expectError('.5', QuantityErrors.notWhole);
    expectError('-1.5', QuantityErrors.notWhole);
    expectError('3.', QuantityErrors.notWhole);
  });

  test('not a number at all', () {
    expectError('abc', QuantityErrors.notNumber);
    expectError('пять', QuantityErrors.notNumber);
    expectError('5шт', QuantityErrors.notNumber);
    expectError('1 000', QuantityErrors.notNumber);
    expectError('1e3', QuantityErrors.notNumber);
    expectError('--5', QuantityErrors.notNumber);
  });

  test('more than one operation may move', () {
    expectError('1000001', QuantityErrors.tooBig);
    expectError('99999999999999999999', QuantityErrors.tooBig);
  });
}
