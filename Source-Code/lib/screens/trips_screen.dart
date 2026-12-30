import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/packsmart_provider.dart';
import '../widgets/trip_card.dart';
import 'create_trip_screen.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final trips =
        _showArchived ? provider.archivedTrips : provider.activeTrips;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PackSmart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          FilterChip(
            label: Text(_showArchived ? 'Archived' : 'Active'),
            selected: _showArchived,
            onSelected: (v) => setState(() => _showArchived = v),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: trips.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showArchived
                          ? Icons.archive_outlined
                          : Icons.luggage_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showArchived ? 'No archived trips' : 'No trips yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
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
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: trips.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => TripCard(trip: trips[index]),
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
}
