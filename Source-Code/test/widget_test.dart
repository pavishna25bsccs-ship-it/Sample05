import 'package:flutter_test/flutter_test.dart';
import 'package:packsmart/models/packing_models.dart';
import 'package:packsmart/services/templates_and_suggestions.dart';

void main() {
  test('PackingItem serialization round-trip', () {
    const item = PackingItem(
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
}
