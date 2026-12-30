import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/packing_models.dart';
import '../services/storage_service.dart';
import '../services/templates_and_suggestions.dart';

class PackSmartProvider extends ChangeNotifier {
  PackSmartProvider({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;
  final _uuid = const Uuid();

  List<Trip> _trips = [];
  List<PackingTemplate> _customTemplates = [];
  List<ForgottenItem> _forgottenItems = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _usePounds = false;
  bool _isLoaded = false;

  List<Trip> get trips => _trips;
  List<Trip> get activeTrips => _trips.where((t) => !t.isArchived).toList();
  List<Trip> get archivedTrips => _trips.where((t) => t.isArchived).toList();
  List<PackingTemplate> get builtInTemplates => PrebuiltTemplates.all();
  List<PackingTemplate> get customTemplates => _customTemplates;
  List<ForgottenItem> get forgottenItems => _forgottenItems;
  List<PackingTemplate> get allTemplates => [
        ..._customTemplates,
        ...PrebuiltTemplates.all(),
      ];
  ThemeMode get themeMode => _themeMode;
  bool get usePounds => _usePounds;
  bool get isLoaded => _isLoaded;

  String formatWeight(double kg) {
    if (_usePounds) {
      return '${(kg * 2.20462).toStringAsFixed(1)} lb';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }

  String formatGrams(int grams) {
    if (grams <= 0) return '';
    if (_usePounds) {
      final oz = grams / 28.3495;
      return '${oz.toStringAsFixed(1)} oz';
    }
    if (grams >= 1000) {
      return '${(grams / 1000).toStringAsFixed(2)} kg';
    }
    return '$grams g';
  }

  Future<void> init() async {
    _trips = await _storage.loadTrips();
    _customTemplates = await _storage.loadCustomTemplates();
    _forgottenItems = await _storage.loadForgottenItems();
    final modeStr = await _storage.loadThemeMode();
    _themeMode = switch (modeStr) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _usePounds = await _storage.loadUsePounds();
    if (_trips.isEmpty) {
      _seedSampleTrip();
      await _storage.saveTrips(_trips);
    }
    _isLoaded = true;
    notifyListeners();
  }

  void _seedSampleTrip() {
    final now = DateTime.now();
    final sampleTemplate = PrebuiltTemplates.all().first;
    _trips = [
      Trip(
        id: _uuid.v4(),
        name: 'Goa Beach Getaway',
        destination: 'Goa, India',
        startDate: now.add(const Duration(days: 7)),
        endDate: now.add(const Duration(days: 11)),
        type: TripType.beach,
        climate: Climate.hot,
        travelers: 2,
        weightLimitKg: 15.0,
        items: sampleTemplate.items
            .map((e) => e.copyWith(id: _uuid.v4()))
            .toList(),
      ),
    ];
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final str = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _storage.saveThemeMode(str);
    notifyListeners();
  }

  Future<void> setUsePounds(bool value) async {
    _usePounds = value;
    await _storage.saveUsePounds(value);
    notifyListeners();
  }

  Trip? getTripById(String id) {
    try {
      return _trips.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Trip> addTrip({
    required String name,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required TripType type,
    required Climate climate,
    int travelers = 1,
    double weightLimitKg = 20.0,
    PackingTemplate? template,
  }) async {
    final items = template == null
        ? <PackingItem>[]
        : template.items
            .map((e) => e.copyWith(id: _uuid.v4(), isPacked: false))
            .toList();
    final trip = Trip(
      id: _uuid.v4(),
      name: name,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      type: type,
      climate: climate,
      travelers: travelers,
      weightLimitKg: weightLimitKg,
      items: items,
    );
    _trips = [trip, ..._trips];
    await _storage.saveTrips(_trips);
    notifyListeners();
    return trip;
  }

  Future<void> updateTrip(Trip updated) async {
    _trips = _trips.map((t) => t.id == updated.id ? updated : t).toList();
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Future<void> deleteTrip(String tripId) async {
    _trips = _trips.where((t) => t.id != tripId).toList();
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Future<void> toggleArchive(String tripId) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    await updateTrip(trip.copyWith(isArchived: !trip.isArchived));
  }

  Future<void> duplicateTrip(String tripId) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    final copy = trip.copyWith(
      id: _uuid.v4(),
      name: '${trip.name} (Copy)',
      isArchived: false,
      items: trip.items
          .map((e) => e.copyWith(id: _uuid.v4(), isPacked: false))
          .toList(),
    );
    _trips = [copy, ..._trips];
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Future<void> addItem(String tripId, PackingItem item) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    await updateTrip(trip.copyWith(items: [...trip.items, item]));
  }

  Future<void> updateItem(String tripId, PackingItem updatedItem) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    final items = trip.items
        .map((i) => i.id == updatedItem.id ? updatedItem : i)
        .toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> toggleItemPacked(String tripId, String itemId) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    final items = trip.items
        .map((i) => i.id == itemId ? i.copyWith(isPacked: !i.isPacked) : i)
        .toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> deleteItem(String tripId, String itemId) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    final items = trip.items.where((i) => i.id != itemId).toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> saveTripAsTemplate(String tripId, String name) async {
    final trip = getTripById(tripId);
    if (trip == null) return;
    final template = PackingTemplate(
      id: _uuid.v4(),
      name: name,
      description: 'Custom template saved from ${trip.name}.',
      type: trip.type,
      climate: trip.climate,
      items: trip.items
          .map((e) => e.copyWith(id: _uuid.v4(), isPacked: false))
          .toList(),
      isCustom: true,
    );
    _customTemplates = [template, ..._customTemplates];
    await _storage.saveCustomTemplates(_customTemplates);
    notifyListeners();
  }

  Future<void> deleteCustomTemplate(String templateId) async {
    _customTemplates =
        _customTemplates.where((t) => t.id != templateId).toList();
    await _storage.saveCustomTemplates(_customTemplates);
    notifyListeners();
  }

  Future<void> updateCustomTemplate(PackingTemplate updated) async {
    final exists = _customTemplates.any((t) => t.id == updated.id);
    if (exists) {
      _customTemplates = _customTemplates
          .map((t) => t.id == updated.id ? updated : t)
          .toList();
    } else {
      _customTemplates = [updated, ..._customTemplates];
    }
    await _storage.saveCustomTemplates(_customTemplates);
    notifyListeners();
  }

  Future<String> exportBackupJson() => _storage.exportBackupJson();

  Future<int> importBackupJson(String json) async {
    final count = await _storage.importBackupJson(json);
    _trips = await _storage.loadTrips();
    _customTemplates = await _storage.loadCustomTemplates();
    notifyListeners();
    return count;
  }

  Future<void> resetSampleData() async {
    _seedSampleTrip();
    _customTemplates = [];
    _forgottenItems = [];
    await _storage.saveTrips(_trips);
    await _storage.saveCustomTemplates(_customTemplates);
    await _storage.saveForgottenItems(_forgottenItems);
    notifyListeners();
  }

  Future<void> addForgottenItem(ForgottenItem item) async {
    _forgottenItems = [item, ..._forgottenItems];
    await _storage.saveForgottenItems(_forgottenItems);
    notifyListeners();
  }

  Future<void> updateForgottenItem(ForgottenItem updated) async {
    _forgottenItems = _forgottenItems
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    await _storage.saveForgottenItems(_forgottenItems);
    notifyListeners();
  }

  Future<void> deleteForgottenItem(String id) async {
    _forgottenItems = _forgottenItems.where((e) => e.id != id).toList();
    await _storage.saveForgottenItems(_forgottenItems);
    notifyListeners();
  }
}
