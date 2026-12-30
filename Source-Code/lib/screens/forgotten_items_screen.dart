import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/packsmart_provider.dart';

class ForgottenItemsScreen extends StatelessWidget {
  const ForgottenItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final activeTrips = provider.activeTrips;
    final pendingEssentials = activeTrips
        .expand((trip) => trip.items
            .where((item) => item.isEssential && !item.isPacked)
            .map((item) => (trip: trip, item: item)))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Forgotten Items')),
      body: pendingEssentials.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'All essential items are packed!',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Unpacked essential items from your active trips will appear here.',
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
              padding: const EdgeInsets.all(16),
              itemCount: pendingEssentials.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = pendingEssentials[index];
                final item = entry.item;
                final trip = entry.trip;
                return Card(
                  child: CheckboxListTile(
                    value: item.isPacked,
                    onChanged: (_) =>
                        provider.toggleItemPacked(trip.id, item.id),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(item.name),
                    subtitle: Text(
                      '${trip.name} • ${item.category.label} • x${item.quantity}',
                    ),
                    secondary: Icon(
                      item.category.icon,
                      color: item.category.color,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
