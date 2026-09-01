/// Provides state management for the bill splitter app, including people, active person, and receipt items.

library;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../models/person.dart';
import '../models/receipt_item.dart';
import '../utils/mock_data.dart';

part 'receipt_providers.g.dart';

const _uuid = Uuid();
const _palette = [
  0xFFE57373, 0xFF64B5F6, 0xFF81C784,
  0xFFFFB74D, 0xFFBA68C8, 0xFF4DB6AC,
];

@riverpod
class People extends _$People {
  @override
  List<Person> build() => List.of(mockPeople);

  void addPerson(String name) {
    final colorHex = _palette[state.length % _palette.length];
    state = [...state, Person(id: _uuid.v4(), name: name, colorHex: colorHex)];
  }

  void removePerson(String id) {
    state = state.where((p) => p.id != id).toList();
    ref.read(receiptItemsProvider.notifier).unclaimPerson(id); // keep items consistent
  }
}

@riverpod
class ActivePerson extends _$ActivePerson {
  @override
  String? build() => null; // UI falls back to the first person until one is tapped

  void select(String id) => state = id;
}

@riverpod
class ReceiptItems extends _$ReceiptItems {
  @override
  List<ReceiptItem> build() => List.of(mockItems);

  void toggleClaim(String itemId, String personId) {
    state = [
      for (final item in state)
        if (item.id == itemId)
          item.copyWith(
            claimedByPersonIds: item.claimedByPersonIds.contains(personId)
                ? item.claimedByPersonIds.where((id) => id != personId).toList()
                : [...item.claimedByPersonIds, personId],
          )
        else
          item,
    ];
  }

  void addItem(String name, int priceMinor) {
    state = [...state, ReceiptItem(id: _uuid.v4(), name: name, priceMinor: priceMinor)];
  }

  void editItem(String itemId, {required String name, required int priceMinor}) {
    state = [
      for (final item in state)
        if (item.id == itemId) item.copyWith(name: name, priceMinor: priceMinor) else item,
    ];
  }

  void removeItem(String itemId) =>
      state = state.where((item) => item.id != itemId).toList();

  void unclaimPerson(String personId) {
    state = [
      for (final item in state)
        item.copyWith(
          claimedByPersonIds:
              item.claimedByPersonIds.where((id) => id != personId).toList(),
        ),
    ];
  }
}
