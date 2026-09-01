/// Receipt calculation utilities.

library;

import '../models/person.dart';
import '../models/receipt_item.dart';

/// One person's share of the bill, all values in integer minor units
class PersonBreakdown {
  final String personId;
  final int itemsMinor;
  final int taxMinor;
  final int tipMinor;

  const PersonBreakdown({
    required this.personId,
    required this.itemsMinor,
    required this.taxMinor,
    required this.tipMinor,
  });

  int get totalMinor => itemsMinor + taxMinor + tipMinor;
}

/// Unclaimed items are reported separately and are not charged to anyone, so a
/// non-zero [unclaimedSubtotalMinor] is the UI's cue to warn the user that some
/// items still need assigning before the totals match the receipt
class ReceiptBreakdown {
  final List<PersonBreakdown> perPerson;
  final int claimedSubtotalMinor;
  final int unclaimedSubtotalMinor;
  final int taxMinor;
  final int tipMinor;

  const ReceiptBreakdown({
    required this.perPerson,
    required this.claimedSubtotalMinor,
    required this.unclaimedSubtotalMinor,
    required this.taxMinor,
    required this.tipMinor,
  });

  /// The receipt total, including any unclaimed items
  int get grandTotalMinor =>
      claimedSubtotalMinor + unclaimedSubtotalMinor + taxMinor + tipMinor;

  bool get hasUnclaimedItems => unclaimedSubtotalMinor > 0;
}

class ReceiptCalculator {
  /// Computes each person's share. Tax and tip are split proportionally to the
  /// value of items each person claimed. Every division uses the
  /// largest-remainder method so rounded pence always reconcile to the exact total.
  ///
  /// Items shared by N people are divided N ways. Items claimed by nobody are
  /// summed into [BillBreakdown.unclaimedSubtotalMinor]. If nobody has claimed
  /// anything, tax and tip fall back to an equal split.
  static ReceiptBreakdown calculate({
    required List<ReceiptItem> items,
    required List<Person> people,
    required int taxMinor,
    required int tipMinor,
  }) {
    assert(taxMinor >= 0 && tipMinor >= 0, 'Tax and tip must be non-negative');

    final personIds = people.map((p) => p.id).toList();
    final itemsByPerson = {for (final id in personIds) id: 0};
    final validIds = personIds.toSet();

    var claimed = 0;
    var unclaimed = 0;

    for (final item in items) {
      assert(item.priceMinor >= 0, 'Item price must be non-negative');

      // Dedupe claim ids and drop any that aren't current participants
      final claimers = item.claimedByPersonIds
          .toSet()
          .where(validIds.contains)
          .toList();

      if (claimers.isEmpty) {
        unclaimed += item.priceMinor;
        continue;
      }

      claimed += item.priceMinor;
      final shares = _distribute(
        item.priceMinor,
        List.filled(claimers.length, 1),
      );
      for (var i = 0; i < claimers.length; i++) {
        itemsByPerson[claimers[i]] = itemsByPerson[claimers[i]]! + shares[i];
      }
    }

    // Weight tax/tip by each person's claimed-item subtotal
    final weights = personIds.map((id) => itemsByPerson[id]!).toList();
    final taxAlloc = _distribute(taxMinor, weights);
    final tipAlloc = _distribute(tipMinor, weights);

    final perPerson = [
      for (var i = 0; i < personIds.length; i++)
        PersonBreakdown(
          personId: personIds[i],
          itemsMinor: itemsByPerson[personIds[i]]!,
          taxMinor: taxAlloc[i],
          tipMinor: tipAlloc[i],
        ),
    ];

    return ReceiptBreakdown(
      perPerson: perPerson,
      claimedSubtotalMinor: claimed,
      unclaimedSubtotalMinor: unclaimed,
      taxMinor: taxMinor,
      tipMinor: tipMinor,
    );
  }

  /// Distributes [total] across entries proportional to [weights] using the
  /// largest-remainder (Hamilton) method, so the result sums to [total]
  /// exactly. Falls back to an equal split when all weights are zero.
  /// Exposed for unit testing.
  static List<int> distributeForTest(int total, List<int> weights) =>
      _distribute(total, weights);

  static List<int> _distribute(int total, List<int> weights) {
    final n = weights.length;
    if (n == 0) return const [];

    var w = weights;
    var wSum = w.fold<int>(0, (a, b) => a + b);
    if (wSum == 0) {
      w = List.filled(n, 1);
      wSum = n;
    }

    final base = List<int>.filled(n, 0);
    final remainder = List<int>.filled(n, 0);
    var allocated = 0;

    for (var i = 0; i < n; i++) {
      final exact = total * w[i];
      base[i] = exact ~/ wSum;
      remainder[i] = exact % wSum;
      allocated += base[i];
    }

    final leftover =
        total - allocated; // 0 <= leftover < n for non-negative input
    final order = List<int>.generate(n, (i) => i)
      ..sort((a, b) {
        final cmp = remainder[b].compareTo(remainder[a]);
        return cmp != 0 ? cmp : a.compareTo(b); // Deterministic tie-break
      });

    for (var k = 0; k < leftover; k++) {
      base[order[k]] += 1;
    }

    return base;
  }
}
