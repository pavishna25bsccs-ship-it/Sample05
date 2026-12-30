import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/packsmart_provider.dart';
import '../widgets/trip_card.dart';
import 'create_trip_screen.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key, this.onOpenTemplates});
  final VoidCallback? onOpenTemplates;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  bool _showArchived = false;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final baseTrips =
        _showArchived ? provider.archivedTrips : provider.activeTrips;
    final query = _searchQuery.trim().toLowerCase();
    final trips = query.isEmpty
        ? baseTrips
        : baseTrips
            .where((t) =>
                t.name.toLowerCase().contains(query) ||
                t.destination.toLowerCase().contains(query))
            .toList();
    final activeTrips = provider.activeTrips;
    final totalItems =
        activeTrips.fold<int>(0, (sum, t) => sum + t.items.length);
    final packedItems =
        activeTrips.fold<int>(0, (sum, t) => sum + t.packedCount);
    final pendingItems = totalItems - packedItems;
    final overallProgress = totalItems == 0 ? 0.0 : packedItems / totalItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PackSmart'),
        actions: [
          FilterChip(
            label: Text(_showArchived ? 'Archived' : 'Active'),
            selected: _showArchived,
            onSelected: (v) => setState(() => _showArchived = v),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _DashboardSummaryCard(
            tripCount: activeTrips.length,
            packedCount: packedItems,
            pendingCount: pendingItems,
            progress: overallProgress,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ShortcutButton(
                  icon: Icons.add_circle_outline,
                  label: 'New Trip',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreateTripScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ShortcutButton(
                  icon: Icons.bookmark_outline,
                  label: 'Saved Lists',
                  onTap: widget.onOpenTemplates ?? () {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ShortcutButton(
                  icon: Icons.report_problem_outlined,
                  label: 'Forgotten',
                  onTap: () => _showForgottenDialog(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _showArchived ? 'Archived Trips' : 'Saved Trips',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search trips by name or destination...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: 10),
          if (trips.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      _showArchived
                          ? Icons.archive_outlined
                          : Icons.luggage_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _showArchived ? 'No archived trips' : 'No trips yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _showArchived
                          ? 'Completed trips you archive will appear here.'
                          : 'Tap "New Trip" to start packing offline.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...trips.map(
              (trip) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TripCard(trip: trip),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateTripScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Trip'),
      ),
    );
  }

  void _showForgottenDialog(BuildContext context) {
    final activeTrips = context.read<PackSmartProvider>().activeTrips;
    final pendingEssentials = activeTrips
        .expand((t) => t.items.where((i) => i.isEssential && !i.isPacked))
        .toList();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pending Essentials & Forgotten Check',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (pendingEssentials.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('All essential items are packed!'),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: pendingEssentials.length,
                  itemBuilder: (_, i) {
                    final item = pendingEssentials[i];
                    return ListTile(
                      leading: Icon(item.category.icon,
                          color: item.category.color),
                      title: Text(item.name),
                      subtitle: Text('x${item.quantity} • Essential'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSummaryCard extends StatelessWidget {
  const _DashboardSummaryCard({
    required this.tripCount,
    required this.packedCount,
    required this.pendingCount,
    required this.progress,
  });

  final int tripCount;
  final int packedCount;
  final int pendingCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = (progress * 100).round();
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$tripCount Active ${tripCount == 1 ? 'Trip' : 'Trips'}',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '$percent% Packed',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            const SizedBox(height: 10),
            Text(
              '$packedCount packed • $pendingCount pending items',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutButton extends StatelessWidget {
  const _ShortcutButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
