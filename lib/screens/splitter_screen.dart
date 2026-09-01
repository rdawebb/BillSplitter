/// The main screen of the bill splitter app, displaying participants and receipt items.

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/person.dart';
import '../models/receipt_item.dart';
import '../providers/receipt_providers.dart';
import '../utils/money.dart';

class SplitterScreen extends ConsumerWidget {
  const SplitterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleProvider);
    final items = ref.watch(receiptItemsProvider);
    final selected = ref.watch(activePersonProvider);

    // Self-healing active selection: default to first, recover if the
    // selected person was removed.
    //
    // Derived per-build rather than written back to activePersonProvider,
    // since providers must not be mutated during build to avoid stale states.
    final ids = people.map((p) => p.id).toSet();
    final activeId = (selected != null && ids.contains(selected))
        ? selected
        : (people.isNotEmpty ? people.first.id : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Split the Bill')),
      body: Column(
        children: [
          _ParticipantBar(people: people, activeId: activeId),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const _EmptyItems()
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) => _ItemTile(
                      item: items[i],
                      people: people,
                      activeId: activeId,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Item'),
      ),
    );
  }
}

class _ParticipantBar extends ConsumerWidget {
  const _ParticipantBar({required this.people, required this.activeId});
  final List<Person> people;
  final String? activeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
    height: 96,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      children: [
        for (final p in people)
          _PersonChip(
            person: p,
            selected: p.id == activeId,
            onTap: () => ref.read(activePersonProvider.notifier).select(p.id),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => _showAddPersonDialog(context, ref),
                customBorder: const CircleBorder(),
                child: const CircleAvatar(
                  radius: 26,
                  child: Icon(Icons.person_add),
                ),
              ),
              const SizedBox(height: 4),
              const Text('Add'),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({
    required this.person,
    required this.selected,
    required this.onTap,
  });
  final Person person;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(person.colorHex);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color,
              child: selected
                  ? const Icon(Icons.check, color: Colors.white)
                  : Text(
                      person.name.isEmpty ? '?' : person.name[0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              person.name,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({
    required this.item,
    required this.people,
    required this.activeId,
  });
  final ReceiptItem item;
  final List<Person> people;
  final String? activeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimers = people
        .where((p) => item.claimedByPersonIds.contains(p.id))
        .toList();
    final claimedByActive =
        activeId != null && item.claimedByPersonIds.contains(activeId);

    return ListTile(
      onTap: activeId == null
          ? null
          : () => ref
                .read(receiptItemsProvider.notifier)
                .toggleClaim(item.id, activeId!),
      leading: Icon(
        claimedByActive ? Icons.check_circle : Icons.circle_outlined,
        color: claimedByActive ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(item.name),
      subtitle: claimers.isEmpty
          ? const Text(
              'Unclaimed',
              style: TextStyle(fontStyle: FontStyle.italic),
            )
          : Wrap(
              spacing: 4,
              children: [
                for (final c in claimers)
                  CircleAvatar(radius: 6, backgroundColor: Color(c.colorHex)),
              ],
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatMinor(item.priceMinor),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'edit') _showItemDialog(context, ref, existing: item);
              if (v == 'delete') {
                ref.read(receiptItemsProvider.notifier).removeItem(item.id);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyItems extends StatelessWidget {
  const _EmptyItems();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'No items yet. Tap “Item” to add one.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

Future<void> _showItemDialog(
  BuildContext context,
  WidgetRef ref, {
  ReceiptItem? existing,
}) async {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final priceCtrl = TextEditingController(
    // Symbol dropped: the field renders '£' as prefixText, and a symbol in
    // the editable text would be re-parsed on save
    text: existing != null ? formatMinor(existing.priceMinor, symbol: '') : '',
  );
  String? error;

  try {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add item' : 'Edit item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: '£',
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final minor = parseMoneyToMinor(priceCtrl.text);
                if (name.isEmpty) return setState(() => error = 'Enter a name');
                if (minor == null || minor < 0) {
                  return setState(() => error = 'Invalid price');
                }
                final n = ref.read(receiptItemsProvider.notifier);
                existing == null
                    ? n.addItem(name, minor)
                    : n.editItem(existing.id, name: name, priceMinor: minor);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  } finally {
    // The dialog route is fully disposed once showDialog's future completes,
    // so the TextFields no longer reference these controllers.
    nameCtrl.dispose();
    priceCtrl.dispose();
  }
}

Future<void> _showAddPersonDialog(BuildContext context, WidgetRef ref) async {
  final nameCtrl = TextEditingController();
  try {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add person'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              ref.read(peopleProvider.notifier).addPerson(name);
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  } finally {
    nameCtrl.dispose();
  }
}
