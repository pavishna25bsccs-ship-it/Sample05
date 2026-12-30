import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/packing_models.dart';
import '../providers/packsmart_provider.dart';

class ForgottenItemsScreen extends StatelessWidget {
  const ForgottenItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final items = provider.forgottenItems;
    final dateFmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Forgotten Items')),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.note_add_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No forgotten items recorded',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manually log items you wish you had packed after a trip so PackSmart remembers next time.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: item.category.color.withValues(alpha: 0.15),
                      child: Icon(item.category.icon, color: item.category.color),
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      [
                        item.category.label,
                        if (item.notes.isNotEmpty) item.notes,
                        dateFmt.format(item.createdAt),
                      ].join(' • '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _showForgottenSheet(context, existing: item),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              provider.deleteForgottenItem(item.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForgottenSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Log Item'),
      ),
    );
  }

  Future<void> _showForgottenSheet(
    BuildContext context, {
    ForgottenItem? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    PackingCategory category =
        existing?.category ?? PackingCategory.travelEssentials;
    DateTime recordedDate = existing?.createdAt ?? DateTime.now();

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
                  existing == null ? 'Log Forgotten Item' : 'Edit Forgotten Item',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Item name',
                    hintText: 'e.g. Travel adapter',
                  ),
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
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Trip type / destination notes',
                    hintText: 'e.g. Trekking • Manali',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date'),
                  subtitle: Text(DateFormat('MMM d, yyyy').format(recordedDate)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: recordedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setSheetState(() => recordedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final provider = context.read<PackSmartProvider>();
                    if (existing == null) {
                      await provider.addForgottenItem(
                        ForgottenItem(
                          id: const Uuid().v4(),
                          tripId: 'manual',
                          name: name,
                          category: category,
                          notes: notesCtrl.text.trim(),
                          createdAt: recordedDate,
                        ),
                      );
                    } else {
                      await provider.updateForgottenItem(
                        existing.copyWith(
                          name: name,
                          category: category,
                          notes: notesCtrl.text.trim(),
                          createdAt: recordedDate,
                        ),
                      );
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: Text(existing == null ? 'Save' : 'Update'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
