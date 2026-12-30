import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/packing_models.dart';
import '../providers/packsmart_provider.dart';
import '../services/templates_and_suggestions.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  String _search = '';
  String _filter = 'all'; // all, unpacked, packed, essential
  PackingCategory? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final trip = provider.getTripById(widget.tripId);
    if (trip == null) {
      return const Scaffold(body: Center(child: Text('Trip not found')));
    }

    final filtered = trip.items.where((item) {
      final matchesSearch = _search.isEmpty ||
          item.name.toLowerCase().contains(_search.toLowerCase());
      final matchesFilter = switch (_filter) {
        'unpacked' => !item.isPacked,
        'packed' => item.isPacked,
        'essential' => item.isEssential,
        _ => true,
      };
      final matchesCategory =
          _categoryFilter == null || item.category == _categoryFilter;
      return matchesSearch && matchesFilter && matchesCategory;
    }).toList();

    final grouped = <PackingCategory, List<PackingItem>>{};
    for (final item in filtered) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final overWeight = trip.totalWeightKg > trip.weightLimitKg;

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        actions: [
          IconButton(
            tooltip: 'Smart Suggestions',
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => _showSuggestionsSheet(context, trip),
          ),
          IconButton(
            tooltip: 'Save as Template',
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () => _saveAsTemplateDialog(context, trip),
          ),
          IconButton(
            tooltip: 'Share Packing List',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _sharePackingList(context, trip),
          ),
          IconButton(
            tooltip: 'Reset Checklist',
            icon: const Icon(Icons.restart_alt_outlined),
            onPressed: () => _confirmResetChecklist(context, trip),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.place_outlined, size: 16),
                            const SizedBox(width: 4),
                            Text(trip.destination),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule_outlined, size: 16),
                            const SizedBox(width: 4),
                            Text('${trip.durationDays} days'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(trip.type.icon, size: 16),
                            const SizedBox(width: 4),
                            Text(trip.type.label),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(trip.climate.icon, size: 16),
                            const SizedBox(width: 4),
                            Text(trip.climate.label),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${trip.packedCount} / ${trip.items.length} packed • ${trip.items.length - trip.packedCount} remaining',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      '${provider.formatWeight(trip.totalWeightKg)} / ${provider.formatWeight(trip.weightLimitKg)}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: overWeight
                                ? Theme.of(context).colorScheme.error
                                : null,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: trip.progress,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in {
                        'all': 'All',
                        'unpacked': 'Unpacked',
                        'packed': 'Packed',
                        'essential': 'Essential',
                      }.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(entry.value),
                            selected: _filter == entry.key,
                            onSelected: (_) =>
                                setState(() => _filter = entry.key),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No items match your filter.'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    children: grouped.entries.map((entry) {
                      final cat = entry.key;
                      final items = entry.value;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(cat.icon, size: 18, color: cat.color),
                                const SizedBox(width: 8),
                                Text(
                                  '${cat.label} (${items.length})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          ...items.map((item) => Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.delete_outline),
                                ),
                                onDismissed: (_) {
                                  provider.deleteItem(trip.id, item.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Removed ${item.name}'),
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () =>
                                            provider.addItem(trip.id, item),
                                      ),
                                    ),
                                  );
                                },
                                child: Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: CheckboxListTile(
                                    value: item.isPacked,
                                    onChanged: (_) => provider.toggleItemPacked(
                                      trip.id,
                                      item.id,
                                    ),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    title: Text(
                                      item.name,
                                      style: TextStyle(
                                        decoration: item.isPacked
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    subtitle: Text([
                                      'x${item.quantity}',
                                      if (item.weightGrams > 0)
                                        provider.formatGrams(
                                          item.totalWeightGrams,
                                        ),
                                      if (item.isEssential) 'Essential',
                                    ].join(' • ')),
                                    secondary: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Decrease quantity',
                                          icon: const Icon(Icons.remove_circle_outline, size: 20),
                                          onPressed: item.quantity > 1
                                              ? () => provider.updateItem(
                                                    trip.id,
                                                    item.copyWith(
                                                        quantity: item.quantity - 1),
                                                  )
                                              : null,
                                        ),
                                        Text('${item.quantity}'),
                                        IconButton(
                                          tooltip: 'Increase quantity',
                                          icon: const Icon(Icons.add_circle_outline, size: 20),
                                          onPressed: () => provider.updateItem(
                                            trip.id,
                                            item.copyWith(
                                                quantity: item.quantity + 1),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Edit item',
                                          icon: const Icon(Icons.edit_outlined, size: 20),
                                          onPressed: () => _showItemSheet(
                                            context,
                                            trip.id,
                                            existing: item,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemSheet(context, trip.id),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  Future<void> _showItemSheet(
    BuildContext context,
    String tripId, {
    PackingItem? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final qtyCtrl =
        TextEditingController(text: (existing?.quantity ?? 1).toString());
    final weightCtrl =
        TextEditingController(text: (existing?.weightGrams ?? 100).toString());
    PackingCategory category = existing?.category ?? PackingCategory.clothing;
    bool isEssential = existing?.isEssential ?? false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Item' : 'Edit Item',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item name'),
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PackingCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: PackingCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.label),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Quantity'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Weight (g each)'),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mark as Essential'),
                  value: isEssential,
                  onChanged: (v) => setSheetState(() => isEssential = v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final qty = int.tryParse(qtyCtrl.text) ?? 1;
                    final grams = int.tryParse(weightCtrl.text) ?? 0;
                    final provider = context.read<PackSmartProvider>();
                    if (existing == null) {
                      await provider.addItem(
                        tripId,
                        PackingItem(
                          id: const Uuid().v4(),
                          name: name,
                          category: category,
                          quantity: qty < 1 ? 1 : qty,
                          weightGrams: grams < 0 ? 0 : grams,
                          isEssential: isEssential,
                        ),
                      );
                    } else {
                      await provider.updateItem(
                        tripId,
                        existing.copyWith(
                          name: name,
                          category: category,
                          quantity: qty < 1 ? 1 : qty,
                          weightGrams: grams < 0 ? 0 : grams,
                          isEssential: isEssential,
                        ),
                      );
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: Text(existing == null ? 'Add' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showSuggestionsSheet(BuildContext context, Trip trip) async {
    final suggestions = SmartSuggestionsEngine.suggestForTrip(trip);
    final provider = context.read<PackSmartProvider>();

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Offline Smart Suggestions',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (suggestions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'All recommended items for this trip are already packed!',
                  textAlign: TextAlign.center,
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: suggestions.length,
                  itemBuilder: (_, i) {
                    final s = suggestions[i];
                    return ListTile(
                      leading: Icon(s.category.icon, color: s.category.color),
                      title: Text(s.name),
                      subtitle: Text('x${s.quantity} • ${s.category.label}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          await provider.addItem(trip.id, s);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAsTemplateDialog(BuildContext context, Trip trip) async {
    final ctrl = TextEditingController(text: '${trip.name} Template');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save as Template'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Template name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && ctrl.text.trim().isNotEmpty && context.mounted) {
      await context
          .read<PackSmartProvider>()
          .saveTripAsTemplate(trip.id, ctrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to custom templates')),
        );
      }
    }
  }

  Future<void> _confirmResetChecklist(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Checklist?'),
        content: const Text(
          'This will mark all items in this trip as unpacked. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final resetItems =
          trip.items.map((i) => i.copyWith(isPacked: false)).toList();
      await context
          .read<PackSmartProvider>()
          .updateTrip(trip.copyWith(items: resetItems));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checklist reset')),
        );
      }
    }
  }

  Future<void> _sharePackingList(BuildContext context, Trip trip) async {
    final buffer = StringBuffer()
      ..writeln('PackSmart — ${trip.name}')
      ..writeln(
          '${trip.destination} • ${trip.durationDays} days • ${trip.type.label} • ${trip.climate.label}')
      ..writeln(
          'Progress: ${trip.packedCount}/${trip.items.length} packed')
      ..writeln();
    for (final item in trip.items) {
      final box = item.isPacked ? '[x]' : '[ ]';
      // Private notes are intentionally omitted by default.
      buffer.writeln('$box ${item.name} (x${item.quantity}) - ${item.category.label}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Packing list copied (private notes excluded)'),
        ),
      );
    }
  }
}
