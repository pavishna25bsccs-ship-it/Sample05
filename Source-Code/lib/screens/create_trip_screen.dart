import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/packing_models.dart';
import '../providers/packsmart_provider.dart';
import '../services/templates_and_suggestions.dart';
import 'trip_detail_screen.dart';

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.initialTemplate});
  final PackingTemplate? initialTemplate;

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  late DateTime _startDate;
  late DateTime _endDate;
  late TripType _type;
  late Climate _climate;
  int _travelers = 1;
  double _weightLimitKg = 20.0;
  PackingTemplate? _selectedTemplate;
  String? _dateError;
  final Set<String> _includedForgottenIds = {};
  final Set<String> _dismissedForgottenIds = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day).add(const Duration(days: 3));
    _endDate = _startDate.add(const Duration(days: 4));
    _selectedTemplate = widget.initialTemplate;
    _type = _selectedTemplate?.type ?? TripType.weekend;
    _climate = _selectedTemplate?.climate ?? Climate.mild;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  int get _durationDays => _endDate.difference(_startDate).inDays + 1;

  bool _validateDates() {
    if (_endDate.isBefore(_startDate)) {
      setState(() {
        _dateError = 'Return date cannot be earlier than departure date.';
      });
      return false;
    }
    setState(() => _dateError = null);
    return true;
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
      _validateDates();
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
      _validateDates();
    }
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final datesValid = _validateDates();
    if (!formValid || !datesValid) return;

    final provider = context.read<PackSmartProvider>();
    final trip = await provider.addTrip(
      name: _nameCtrl.text.trim(),
      destination: _destCtrl.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      type: _type,
      climate: _climate,
      travelers: _travelers,
      weightLimitKg: _weightLimitKg,
      template: _selectedTemplate,
    );

    if (_selectedTemplate == null) {
      final generatedItems = SmartSuggestionsEngine.generateListForTrip(trip);
      await provider.updateTrip(trip.copyWith(items: generatedItems));
    }

    // Merge user-selected "Forgot Last Time" items without duplicates
    final currentTrip = provider.getTripById(trip.id) ?? trip;
    final existingNames =
        currentTrip.items.map((e) => e.name.trim().toLowerCase()).toSet();
    final selectedForgotten = provider.forgottenItems
        .where((f) =>
            _includedForgottenIds.contains(f.id) &&
            !_dismissedForgottenIds.contains(f.id))
        .toList();
    for (final f in selectedForgotten) {
      final key = f.name.trim().toLowerCase();
      if (!existingNames.contains(key)) {
        existingNames.add(key);
        await provider.addItem(
          trip.id,
          PackingItem(
            id: '${f.id}_${DateTime.now().microsecondsSinceEpoch}',
            name: f.name,
            category: f.category,
            quantity: f.quantity,
            isEssential: true,
            notes: 'Forgot last time',
          ),
        );
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TripDetailScreen(tripId: trip.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PackSmartProvider>();
    final templates = provider.allTemplates;
    final forgottenCandidates = provider.forgottenItems
        .where((f) => !_dismissedForgottenIds.contains(f.id))
        .toList();
    final dateFmt = DateFormat('MMM d, yyyy');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Trip')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Trip name',
                hintText: 'e.g. Summer in Lisbon',
                prefixIcon: Icon(Icons.title_outlined),
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return 'Please enter a trip name.';
                if (text.length < 2) {
                  return 'Trip name must be at least 2 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _destCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Destination',
                hintText: 'e.g. Lisbon, Portugal',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return 'Please enter a destination.';
                if (text.length < 2) {
                  return 'Destination must be at least 2 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.flight_takeoff_outlined),
                      title: const Text('Departure'),
                      subtitle: Text(dateFmt.format(_startDate)),
                      onTap: _pickStartDate,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.flight_land_outlined),
                      title: const Text('Return'),
                      subtitle: Text(dateFmt.format(_endDate)),
                      onTap: _pickEndDate,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.schedule_outlined, size: 16),
                  label: Text(
                    _durationDays >= 1
                        ? 'Duration: $_durationDays ${_durationDays == 1 ? 'day' : 'days'}'
                        : 'Invalid duration',
                  ),
                ),
              ],
            ),
            if (_dateError != null) ...[
              const SizedBox(height: 6),
              Text(
                _dateError!,
                style: TextStyle(color: scheme.error, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            Text('Trip type', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TripType.values.map((t) {
                return ChoiceChip(
                  avatar: Icon(t.icon, size: 18),
                  label: Text(t.label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Weather / Climate',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Climate.values.map((c) {
                return ChoiceChip(
                  avatar: Icon(c.icon, size: 18),
                  label: Text(c.label),
                  tooltip: c.description,
                  selected: _climate == c,
                  onSelected: (_) => setState(() => _climate = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 6),
            Text(
              _climate.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.outline,
                  ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<PackingTemplate?>(
              initialValue: _selectedTemplate,
              decoration: const InputDecoration(
                labelText: 'Pre-fill from template (optional)',
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Start blank')),
                ...templates.map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text('${t.name} (${t.items.length} items)'),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _selectedTemplate = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Travelers: $_travelers'),
                      Slider(
                        value: _travelers.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        onChanged: (v) => setState(() => _travelers = v.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Limit: ${_weightLimitKg.toStringAsFixed(0)} kg'),
                      Slider(
                        value: _weightLimitKg,
                        min: 7,
                        max: 32,
                        divisions: 25,
                        onChanged: (v) => setState(() => _weightLimitKg = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (forgottenCandidates.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Forgot Last Time',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: scheme.error),
              ),
              const SizedBox(height: 8),
              ...forgottenCandidates.map((f) {
                final included = _includedForgottenIds.contains(f.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: included,
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        _includedForgottenIds.add(f.id);
                      } else {
                        _includedForgottenIds.remove(f.id);
                      }
                    }),
                    title: Text(f.name),
                    subtitle: Text('Forgot Last Time • ${f.category.label}'),
                    secondary: IconButton(
                      tooltip: 'Dismiss',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() {
                        _dismissedForgottenIds.add(f.id);
                        _includedForgottenIds.remove(f.id);
                      }),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: const Text('Generate Packing List'),
            ),
          ],
        ),
      ),
    );
  }
}
