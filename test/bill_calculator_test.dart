/// Tests for the [ReceiptCalculator] class.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:bill_splitter/models/person.dart';
import 'package:bill_splitter/models/receipt_item.dart';
import 'package:bill_splitter/utils/calculator.dart';
import 'package:bill_splitter/utils/money.dart';

Person _p(String id) => Person(id: id, name: id, colorHex: 0xFF000000);

ReceiptItem _item(String id, int priceMinor, List<String> claimedBy) =>
    ReceiptItem(
      id: id,
      name: id,
      priceMinor: priceMinor,
      claimedByPersonIds: claimedBy,
    );

int _sum(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);

void main() {
  group('distribute (largest-remainder)', () {
    test('even split returns equal shares', () {
      expect(ReceiptCalculator.distributeForTest(1000, [1, 1]), [500, 500]);
    });

    test('indivisible split still sums to total', () {
      final r = ReceiptCalculator.distributeForTest(1000, [1, 1, 1]);
      expect(_sum(r), 1000);
      expect(r, [334, 333, 333]);
    });

    test('proportional weights', () {
      expect(ReceiptCalculator.distributeForTest(100, [700, 300]), [70, 30]);
    });

    test('rounding reconciles to exact total', () {
      final r = ReceiptCalculator.distributeForTest(100, [333, 333, 334]);
      expect(_sum(r), 100);
      expect(r, [33, 33, 34]);
    });

    test('all-zero weights fall back to equal split', () {
      final r = ReceiptCalculator.distributeForTest(100, [0, 0, 0]);
      expect(_sum(r), 100);
      expect(r, [34, 33, 33]);
    });

    test('single penny among two goes to one person', () {
      expect(ReceiptCalculator.distributeForTest(1, [1, 1]), [1, 0]);
    });

    test('zero total distributes nothing', () {
      expect(ReceiptCalculator.distributeForTest(0, [5, 3]), [0, 0]);
    });
  });

  group('BillCalculator.calculate', () {
    test('two-way shared item splits evenly', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 1000, ['p1', 'p2']),
        ],
        people: [_p('p1'), _p('p2')],
        taxMinor: 0,
        tipMinor: 0,
      );
      expect(b.perPerson.map((e) => e.totalMinor), [500, 500]);
      expect(b.grandTotalMinor, 1000);
    });

    test('tax and tip split proportionally to claimed value', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 700, ['p1']),
          _item('b', 300, ['p2']),
        ],
        people: [_p('p1'), _p('p2')],
        taxMinor: 100, // £1.00
        tipMinor: 200, // £2.00
      );
      final p1 = b.perPerson.firstWhere((e) => e.personId == 'p1');
      final p2 = b.perPerson.firstWhere((e) => e.personId == 'p2');
      expect(p1.taxMinor, 70);
      expect(p1.tipMinor, 140);
      expect(p2.taxMinor, 30);
      expect(p2.tipMinor, 60);
      expect(p1.totalMinor, 700 + 70 + 140);
      expect(p2.totalMinor, 300 + 30 + 60);
    });

    test('shared item with awkward thirds plus tax reconciles', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 1000, ['p1', 'p2', 'p3']),
        ],
        people: [_p('p1'), _p('p2'), _p('p3')],
        taxMinor: 100,
        tipMinor: 0,
      );
      // Items reconcile to 1000, tax to 100, grand total exact.
      expect(_sum(b.perPerson.map((e) => e.itemsMinor)), 1000);
      expect(_sum(b.perPerson.map((e) => e.taxMinor)), 100);
      expect(_sum(b.perPerson.map((e) => e.totalMinor)), 1100);
      expect(b.grandTotalMinor, 1100);
    });

    test('unclaimed items are reported, not charged to anyone', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 500, ['p1']),
          _item('b', 300, []), // nobody claimed it
        ],
        people: [_p('p1'), _p('p2')],
        taxMinor: 0,
        tipMinor: 0,
      );
      expect(b.claimedSubtotalMinor, 500);
      expect(b.unclaimedSubtotalMinor, 300);
      expect(b.hasUnclaimedItems, isTrue);
      expect(_sum(b.perPerson.map((e) => e.totalMinor)), 500);
      expect(b.grandTotalMinor, 800);
    });

    test('tax/tip fall back to equal split when nothing is claimed', () {
      final b = ReceiptCalculator.calculate(
        items: [_item('a', 1000, [])],
        people: [_p('p1'), _p('p2'), _p('p3')],
        taxMinor: 100,
        tipMinor: 0,
      );
      expect(_sum(b.perPerson.map((e) => e.taxMinor)), 100);
      expect(b.perPerson.map((e) => e.taxMinor), [34, 33, 33]);
    });

    test('stale / duplicate claim ids are ignored safely', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 600, ['p1', 'p1', 'ghost']), // dup + non-participant
        ],
        people: [_p('p1'), _p('p2')],
        taxMinor: 0,
        tipMinor: 0,
      );
      final p1 = b.perPerson.firstWhere((e) => e.personId == 'p1');
      expect(p1.itemsMinor, 600); // counted once, ghost dropped
      expect(b.claimedSubtotalMinor, 600);
    });

    test('invariant: per-person totals always reconcile', () {
      final b = ReceiptCalculator.calculate(
        items: [
          _item('a', 600, ['p1']),
          _item('b', 400, ['p2']),
          _item('c', 1000, ['p1', 'p2', 'p3']),
        ],
        people: [_p('p1'), _p('p2'), _p('p3')],
        taxMinor: 153,
        tipMinor: 200,
      );
      expect(
        _sum(b.perPerson.map((e) => e.totalMinor)),
        b.claimedSubtotalMinor + b.taxMinor + b.tipMinor,
      );
    });
  });

  group('money parsing/formatting', () {
    test('parses common forms without using double', () {
      expect(parseMoneyToMinor('4.99'), 499);
      expect(parseMoneyToMinor('12'), 1200);
      expect(parseMoneyToMinor('0.05'), 5);
      expect(parseMoneyToMinor('£1,234.50'), 123450);
      expect(parseMoneyToMinor('.5'), 50);
    });

    test('truncates extra fractional digits', () {
      expect(parseMoneyToMinor('1.999'), 199);
    });

    test('rejects garbage', () {
      expect(parseMoneyToMinor('abc'), isNull);
      expect(parseMoneyToMinor('1.2.3'), isNull);
      expect(parseMoneyToMinor(''), isNull);
    });

    test('formats minor units', () {
      expect(formatMinor(499), '£4.99');
      expect(formatMinor(5), '£0.05');
      expect(formatMinor(123450), '£1234.50');
    });
  });
}
