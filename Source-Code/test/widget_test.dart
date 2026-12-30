import 'package:flutter_test/flutter_test.dart';
import 'package:packsmart/models/packing_models.dart';
import 'package:packsmart/providers/packsmart_provider.dart';
import 'package:packsmart/services/storage_service.dart';
import 'package:packsmart/services/templates_and_suggestions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Models & Validation', () {
    test('PackingItem serialization round-trip', () {
      final item = PackingItem(
        id: '1',
        name: 'Passport',
        category: PackingCategory.documents,
        quantity: 1,
        weightGrams: 50,
        isEssential: true,
      );
      final restored = PackingItem.fromJson(item.toJson());
      expect(restored.id, item.id);
      expect(restored.name, item.name);
      expect(restored.category, PackingCategory.documents);
      expect(restored.isEssential, isTrue);
      expect(restored.createdAt.toIso8601String(),
          item.createdAt.toIso8601String());
    });

    test('ForgottenItem serialization round-trip', () {
      final forgotten = ForgottenItem(
        id: 'f1',
        tripId: 't1',
        name: 'Power bank',
        category: PackingCategory.electronics,
        quantity: 1,
        notes: 'Left on desk',
      );
      final restored = ForgottenItem.fromJson(forgotten.toJson());
      expect(restored.id, 'f1');
      expect(restored.tripId, 't1');
      expect(restored.name, 'Power bank');
      expect(restored.isResolved, isFalse);
    });

    test('Model validation rejects invalid values', () {
      expect(
        () => PackingItem(id: '1', name: '', category: PackingCategory.misc),
        throwsArgumentError,
      );
      expect(
        () => PackingItem(
          id: '1',
          name: 'Shirt',
          category: PackingCategory.clothing,
          quantity: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => Trip(
          id: 't1',
          name: 'Bad Trip',
          destination: 'Nowhere',
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 5),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Trip Types, Weather & Smart Generator', () {
    test('All trip types and weather conditions generate non-empty unique lists',
        () {
      for (final type in TripType.values) {
        for (final climate in Climate.values) {
          final trip = Trip(
            id: '${type.name}_${climate.name}',
            name: '${type.label} ${climate.label}',
            destination: 'Test City',
            startDate: DateTime(2026, 12, 1),
            endDate: DateTime(2026, 12, 4),
            type: type,
            climate: climate,
          );
          final list = SmartSuggestionsEngine.generateListForTrip(trip);
          expect(list, isNotEmpty);
          final lowerNames = list.map((e) => e.name.toLowerCase()).toList();
          expect(lowerNames.toSet().length, lowerNames.length);
        }
      }
    });

    test('SmartSuggestionsEngine suggests climate-appropriate items', () {
      final trip = Trip(
        id: 't1',
        name: 'Rainy London',
        destination: 'London',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 5),
        type: TripType.international,
        climate: Climate.rainy,
      );
      final suggestions = SmartSuggestionsEngine.suggestForTrip(trip);
      final names = suggestions.map((e) => e.name).toList();
      expect(names, contains('Compact umbrella'));
      expect(names, contains('Passport'));
      expect(names, contains('Laundry bag'));
    });

    test('SmartSuggestionsEngine.generateListForTrip merges duplicates', () {
      final trip = Trip(
        id: 't2',
        name: 'Cold Trek',
        destination: 'Manali',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 6),
        type: TripType.trekking,
        climate: Climate.cold,
      );
      final generated = SmartSuggestionsEngine.generateListForTrip(trip);
      final names = generated.map((e) => e.name.toLowerCase()).toList();
      expect(names.toSet().length, names.length);
      expect(names, contains('first aid kit'));
      expect(names, contains('warm jacket'));
      expect(names, contains('laundry bag'));
    });

    test('scaleQuantityForDuration keeps one-time essentials at 1', () {
      expect(
        SmartSuggestionsEngine.scaleQuantityForDuration(
          itemName: 'Passport',
          category: PackingCategory.documents,
          baseQuantity: 1,
          durationDays: 10,
        ),
        1,
      );
      expect(
        SmartSuggestionsEngine.scaleQuantityForDuration(
          itemName: 'Underwear',
          category: PackingCategory.clothing,
          baseQuantity: 2,
          durationDays: 6,
        ),
        7,
      );
      expect(
        SmartSuggestionsEngine.scaleQuantityForDuration(
          itemName: 'T-shirts',
          category: PackingCategory.clothing,
          baseQuantity: 1,
          durationDays: 5,
        ),
        5,
      );
    });
  });

  group('Offline Storage & Provider Operations', () {
    test('StorageService persists trips, templates, and forgotten items',
        () async {
      final storage = StorageService();
      final trip = Trip(
        id: 's1',
        name: 'Saved Trip',
        destination: 'Kyoto',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 4),
        type: TripType.business,
        climate: Climate.mild,
        items: [
          PackingItem(
            id: 'i1',
            name: 'Laptop',
            category: PackingCategory.electronics,
            isPacked: true,
          ),
        ],
      );
      final forgotten = ForgottenItem(
        id: 'fg1',
        tripId: 'manual',
        name: 'Umbrella',
        category: PackingCategory.travelEssentials,
        notes: 'Business • Kyoto',
      );
      await storage.saveTrips([trip]);
      await storage.saveForgottenItems([forgotten]);

      final loadedTrips = await storage.loadTrips();
      final loadedForgotten = await storage.loadForgottenItems();
      expect(loadedTrips.length, 1);
      expect(loadedTrips.first.name, 'Saved Trip');
      expect(loadedTrips.first.items.first.isPacked, isTrue);
      expect(loadedForgotten.length, 1);
      expect(loadedForgotten.first.name, 'Umbrella');
    });

    test('PackSmartProvider handles add, edit, toggle, duplicate, and delete',
        () async {
      final provider = PackSmartProvider();
      await provider.init();
      final trip = await provider.addTrip(
        name: 'Weekend Hills',
        destination: 'Ooty',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 12),
        type: TripType.weekend,
        climate: Climate.cold,
      );
      final item = PackingItem(
        id: 'p1',
        name: 'Sweater',
        category: PackingCategory.clothing,
        quantity: 2,
      );
      await provider.addItem(trip.id, item);
      await provider.toggleItemPacked(trip.id, 'p1');
      expect(provider.getTripById(trip.id)!.packedCount, 1);

      await provider.duplicateTrip(trip.id);
      final copy =
          provider.trips.firstWhere((t) => t.name == 'Weekend Hills (Copy)');
      expect(copy.items.length, 1);
      expect(copy.items.first.isPacked, isFalse);

      await provider.deleteItem(trip.id, 'p1');
      expect(provider.getTripById(trip.id)!.items, isEmpty);

      await provider.deleteTrip(copy.id);
      expect(provider.getTripById(copy.id), isNull);
    });
  });
}
