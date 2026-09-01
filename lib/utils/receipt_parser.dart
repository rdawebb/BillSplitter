// Receipt parsing utilities

library;

import '../models/ocr_line.dart';
import '../models/receipt_item.dart';
import 'money.dart';

/// Matches a price like 8.95 or 8,95, not embedded in a longer number.
final _priceRe = RegExp(r'(?<![\d.,])\d{1,4}[.,]\d{2}(?![\d])');

/// Rows that are receipt bookkeeping, not orderable items.
final _skipRe = RegExp(
  r'\b(sub\s*total|subtotal|total|vat|tax|service|gratuity|tip|discount|'
  r'change|cash|card|balance|due|amount|visa|mastercard|amex|thank|receipt|'
  r'invoice|order|table|server)\b',
  caseSensitive: false,
);

class ReceiptParser {
  /// Groups [lines] into visual rows and extracts item candidates.
  ///
  /// The row tolerance is a fraction of average text height rather than a fixed
  /// pixel value, so results are stable across image resolutions.
  /// Output is always a starting point for the user to correct by hand.
  static List<ReceiptItem> parse(
    List<OcrLine> lines, {
    required String Function() idGenerator,
    double toleranceFactor = 0.5,
  }) {
    if (lines.isEmpty) return const [];

    final rows = groupIntoRows(lines, toleranceFactor: toleranceFactor);
    final items = <ReceiptItem>[];

    for (final row in rows) {
      final sorted = [...row]..sort((a, b) => a.left.compareTo(b.left));
      final text = sorted.map((l) => l.text).join(' ').trim();

      final matches = _priceRe.allMatches(text).toList();
      if (matches.isEmpty) continue; // no price -> not an item row
      if (_skipRe.hasMatch(text)) continue; // subtotal / tax / total / payment

      // Rightmost price is the line total on virtually every receipt layout.
      final priceText = matches.last.group(0)!.replaceAll(',', '.');
      final priceMinor = parseMoneyToMinor(priceText);
      if (priceMinor == null || priceMinor <= 0) continue;

      final name = text
          .replaceAll(_priceRe, '')
          .trim()
          .replaceAll(RegExp(r'^[\s.\-:x*]+|[\s.\-:x*]+$'), '');
      if (name.isEmpty) continue; // price with no description

      items.add(
        ReceiptItem(id: idGenerator(), name: name, priceMinor: priceMinor),
      );
    }
    return items;
  }

  /// Clusters lines whose vertical centres fall within tolerance of each other.
  /// Exposed for testing.
  static List<List<OcrLine>> groupIntoRows(
    List<OcrLine> lines, {
    double toleranceFactor = 0.5,
  }) {
    final avgHeight =
        lines.map((l) => l.height).reduce((a, b) => a + b) / lines.length;
    final tolerance = avgHeight * toleranceFactor;

    final sorted = [...lines]..sort((a, b) => a.centerY.compareTo(b.centerY));
    final rows = <List<OcrLine>>[];

    for (final line in sorted) {
      final row = rows.isEmpty ? null : rows.last;
      if (row != null) {
        final rowCenter =
            row.map((l) => l.centerY).reduce((a, b) => a + b) / row.length;
        if ((line.centerY - rowCenter).abs() <= tolerance) {
          row.add(line);
          continue;
        }
      }
      rows.add([line]);
    }
    return rows;
  }
}
