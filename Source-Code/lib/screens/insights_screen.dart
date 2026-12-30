import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/packing_models.dart';
import '../providers/packsmart_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final trips = provider.activeTrips;

    final totalItems = trips.fold<int>(0, (s, t) => s + t.items.length);
    final packedItems = trips.fold<int>(0, (s, t) => s + t.packedCount);
    final totalWeightKg =
        trips.fold<double>(0, (s, t) => s + t.totalWeightKg);

    final byCategory = <PackingCategory, int>{};
    for (final trip in trips) {
      for (final item in trip.items) {
        byCategory[item.category] =
            (byCategory[item.category] ?? 0) + item.totalWeightGrams;
      }
    }
    final maxCatGrams =
        byCategory.values.fold<int>(1, (m, v) => v > m ? v : m);

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Active Trips',
                  value: '${trips.length}',
                  icon: Icons.luggage_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Items Packed',
                  value: '$packedItems / $totalItems',
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatCard(
            label: 'Total Estimated Luggage Weight',
            value: provider.formatWeight(totalWeightKg),
            icon: Icons.scale_outlined,
          ),
          const SizedBox(height: 20),
          Text(
            'Weight by Category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (byCategory.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Add items to a trip to see your category weight breakdown.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: byCategory.entries.map((entry) {
                    final cat = entry.key;
                    final grams = entry.value;
                    final ratio = grams / maxCatGrams;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(cat.icon, size: 18, color: cat.color),
                              const SizedBox(width: 8),
                              Expanded(child: Text(cat.label)),
                              Text(provider.formatGrams(grams)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              color: cat.color,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.outline,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
