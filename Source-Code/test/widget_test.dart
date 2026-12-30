import 'package:flutter_test/flutter_test.dart';
import 'package:packsmart/models/packing_models.dart';
import 'package:packsmart/services/templates_and_suggestions.dart';

void main() {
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
    expect(restored.createdAt.toIso8601String(), item.createdAt.toIso8601String());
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
      () => PackingItem(
        id: '1',
        name: '',
        category: PackingCategory.misc,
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
    expect(names.toSet().length, names.length); // no duplicates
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
  });
}
