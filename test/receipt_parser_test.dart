// Tests for the receipt parser.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:bill_splitter/models/ocr_line.dart';
import 'package:bill_splitter/utils/receipt_parser.dart';

var _n = 0;
String _id() => 'id${_n++}';

OcrLine _l(String text, double top, double left) =>
    OcrLine(text: text, top: top, bottom: top + 18, left: left);

void main() {
  setUp(() => _n = 0);

  test('extracts items and rejects summary rows', () {
    final items = ReceiptParser.parse([
      _l('BURGER SHACK', 10, 20),
      _l('Cheeseburger', 60, 20),
      _l('8.95', 61, 300),
      _l('Fries', 90, 20),
      _l('3.50', 91, 300),
      _l('Milkshake', 120, 20),
      _l('4.25', 122, 300),
      _l('Sub Total', 170, 20),
      _l('16.70', 170, 300),
      _l('VAT @ 20%', 200, 20),
      _l('3.34', 200, 300),
      _l('TOTAL', 230, 20),
      _l('20.04', 230, 300),
      _l('Card **** 4417', 270, 20),
      _l('Thank you!', 300, 20),
    ], idGenerator: _id);

    expect(items.map((i) => i.name), ['Cheeseburger', 'Fries', 'Milkshake']);
    expect(items.map((i) => i.priceMinor), [895, 350, 425]);
  });

  test('handles comma decimal separator', () {
    final items = ReceiptParser.parse([
      _l('Espresso', 10, 20),
      _l('2,40', 10, 300),
    ], idGenerator: _id);
    expect(items.single.priceMinor, 240);
  });

  test('takes the rightmost price when a row has two', () {
    final items = ReceiptParser.parse([
      _l('2 x 4.50', 10, 20),
      _l('9.00', 10, 300),
    ], idGenerator: _id);
    expect(items.single.priceMinor, 900);
  });

  test('ignores rows with no price and rows with no name', () {
    final items = ReceiptParser.parse([
      _l('Just a heading', 10, 20),
      _l('7.50', 40, 300),
    ], idGenerator: _id);
    expect(items, isEmpty);
  });

  test('grouping tolerance scales with text height', () {
    // Large text, 20px offset — same row.
    final big = ReceiptParser.groupIntoRows([
      OcrLine(text: 'A', top: 0, bottom: 80, left: 0),
      OcrLine(text: 'B', top: 20, bottom: 100, left: 300),
    ]);
    expect(big.length, 1);

    // Small text, same 20px offset — different rows.
    final small = ReceiptParser.groupIntoRows([
      OcrLine(text: 'A', top: 0, bottom: 10, left: 0),
      OcrLine(text: 'B', top: 20, bottom: 30, left: 300),
    ]);
    expect(small.length, 2);
  });

  test('empty input yields no items', () {
    expect(ReceiptParser.parse([], idGenerator: _id), isEmpty);
  });
}
