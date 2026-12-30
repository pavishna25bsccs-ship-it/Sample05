import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/packing_models.dart';
import '../providers/packsmart_provider.dart';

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

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().add(const Duration(days: 3));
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

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PackSmartProvider>();
    await provider.addTrip(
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
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final templates = context.watch<PackSmartProvider>().allTemplates;
    final dateFmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('New Trip')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Trip name',
                hintText: 'e.g. Summer in Lisbon',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a trip name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _destCtrl,
              decoration: const InputDecoration(
                labelText: 'Destination',
                hintText: 'e.g. Lisbon, Portugal',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a destination'
                  : null,
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.date_range_outlined),
                title: const Text('Dates'),
                subtitle: Text(
                  '${dateFmt.format(_startDate)} – ${dateFmt.format(_endDate)} (${_endDate.difference(_startDate).inDays + 1} days)',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickDateRange,
              ),
            ),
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
            Text('Climate', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Climate.values.map((c) {
                return ChoiceChip(
                  avatar: Icon(c.icon, size: 18),
                  label: Text(c.label),
                  selected: _climate == c,
                  onSelected: (_) => setState(() => _climate = c),
                );
              }).toList(),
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
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Create Trip'),
            ),
          ],
        ),
      ),
    );
  }
}
