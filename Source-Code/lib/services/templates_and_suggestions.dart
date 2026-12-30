import 'package:uuid/uuid.dart';
import '../models/packing_models.dart';

const _uuid = Uuid();

PackingItem _item(
  String name,
  PackingCategory category, {
  int quantity = 1,
  int weightGrams = 100,
  bool essential = false,
}) {
  return PackingItem(
    id: _uuid.v4(),
    name: name,
    category: category,
    quantity: quantity,
    weightGrams: weightGrams,
    isEssential: essential,
  );
}

class PrebuiltTemplates {
  static List<PackingTemplate> all() => [
        PackingTemplate(
          id: 'tpl_beach',
          name: 'Beach Vacation',
          description: 'Sun, swim, and relaxed coastal essentials.',
          type: TripType.beach,
          climate: Climate.hot,
          items: [
            _item('Swimsuit', PackingCategory.clothing, quantity: 2, weightGrams: 180, essential: true),
            _item('Flip-flops', PackingCategory.clothing, weightGrams: 300),
            _item('Sunglasses', PackingCategory.misc, weightGrams: 50, essential: true),
            _item('Sunscreen SPF 50', PackingCategory.toiletries, weightGrams: 200, essential: true),
            _item('Beach towel', PackingCategory.gear, weightGrams: 450),
            _item('Sun hat', PackingCategory.clothing, weightGrams: 120),
            _item('Light shirts', PackingCategory.clothing, quantity: 4, weightGrams: 150),
            _item('Shorts', PackingCategory.clothing, quantity: 3, weightGrams: 200),
            _item('Power bank', PackingCategory.electronics, weightGrams: 250),
            _item('Reusable water bottle', PackingCategory.gear, weightGrams: 220),
          ],
        ),
        PackingTemplate(
          id: 'tpl_business',
          name: 'Business Trip',
          description: 'Sharp attire, laptop gear, and travel documents.',
          type: TripType.business,
          climate: Climate.mild,
          items: [
            _item('Laptop & charger', PackingCategory.electronics, weightGrams: 1600, essential: true),
            _item('Blazer / Suit', PackingCategory.clothing, weightGrams: 900, essential: true),
            _item('Dress shirts', PackingCategory.clothing, quantity: 3, weightGrams: 220, essential: true),
            _item('Dress shoes', PackingCategory.clothing, weightGrams: 750),
            _item('ID / Passport', PackingCategory.documents, weightGrams: 40, essential: true),
            _item('Business cards', PackingCategory.documents, weightGrams: 60),
            _item('Notebook & pen', PackingCategory.misc, weightGrams: 250),
            _item('Phone charger', PackingCategory.electronics, weightGrams: 120, essential: true),
            _item('Toiletries pouch', PackingCategory.toiletries, weightGrams: 400),
          ],
        ),
        PackingTemplate(
          id: 'tpl_weekend',
          name: 'Weekend Getaway',
          description: 'Compact 2–3 day essentials that fit in one bag.',
          type: TripType.weekend,
          climate: Climate.mild,
          items: [
            _item('T-shirts', PackingCategory.clothing, quantity: 3, weightGrams: 150, essential: true),
            _item('Jeans / Casual pants', PackingCategory.clothing, weightGrams: 500, essential: true),
            _item('Underwear & socks', PackingCategory.clothing, quantity: 3, weightGrams: 70, essential: true),
            _item('Toothbrush & toothpaste', PackingCategory.toiletries, weightGrams: 110, essential: true),
            _item('Phone charger', PackingCategory.electronics, weightGrams: 120, essential: true),
            _item('Wallet & ID', PackingCategory.documents, weightGrams: 100, essential: true),
            _item('Light jacket', PackingCategory.clothing, weightGrams: 450),
          ],
        ),
        PackingTemplate(
          id: 'tpl_trekking',
          name: 'Trekking & Hiking',
          description: 'Trail-ready gear, layers, medicines, and first-aid basics.',
          type: TripType.trekking,
          climate: Climate.cold,
          items: [
            _item('Hiking boots', PackingCategory.gear, weightGrams: 1100, essential: true),
            _item('Daypack', PackingCategory.gear, weightGrams: 650, essential: true),
            _item('Headlamp', PackingCategory.travelEssentials, weightGrams: 120, essential: true),
            _item('First aid kit', PackingCategory.firstAid, weightGrams: 300, essential: true),
            _item('Pain relievers / ORS', PackingCategory.medicine, weightGrams: 80, essential: true),
            _item('Rain jacket', PackingCategory.clothing, weightGrams: 350, essential: true),
            _item('Thermal base layer', PackingCategory.clothing, weightGrams: 280),
            _item('Water bottle (1L)', PackingCategory.travelEssentials, weightGrams: 200, essential: true),
            _item('Insect repellent', PackingCategory.toiletries, weightGrams: 120),
          ],
        ),
        PackingTemplate(
          id: 'tpl_camping',
          name: 'Camping & Hiking',
          description: 'Trail-ready gear, layers, and first-aid basics.',
          type: TripType.camping,
          climate: Climate.cold,
          items: [
            _item('Hiking boots', PackingCategory.gear, weightGrams: 1100, essential: true),
            _item('Daypack', PackingCategory.gear, weightGrams: 650, essential: true),
            _item('Headlamp', PackingCategory.gear, weightGrams: 120, essential: true),
            _item('First aid kit', PackingCategory.medicine, weightGrams: 300, essential: true),
            _item('Rain jacket', PackingCategory.clothing, weightGrams: 350, essential: true),
            _item('Thermal base layer', PackingCategory.clothing, weightGrams: 280),
            _item('Water bottle (1L)', PackingCategory.gear, weightGrams: 200, essential: true),
            _item('Insect repellent', PackingCategory.toiletries, weightGrams: 120),
          ],
        ),
        PackingTemplate(
          id: 'tpl_international',
          name: 'International Flight',
          description: 'Passport, adapters, comfort items, and meds.',
          type: TripType.international,
          climate: Climate.mild,
          items: [
            _item('Passport & visas', PackingCategory.documents, weightGrams: 60, essential: true),
            _item('Travel adapter', PackingCategory.electronics, weightGrams: 150, essential: true),
            _item('Boarding passes', PackingCategory.documents, weightGrams: 20, essential: true),
            _item('Travel insurance info', PackingCategory.documents, weightGrams: 20, essential: true),
            _item('Neck pillow', PackingCategory.misc, weightGrams: 300),
            _item('Headphones', PackingCategory.electronics, weightGrams: 260),
            _item('Prescription meds', PackingCategory.medicine, weightGrams: 150, essential: true),
            _item('Change of clothes (carry-on)', PackingCategory.clothing, weightGrams: 400),
          ],
        ),
        PackingTemplate(
          id: 'tpl_winter',
          name: 'Winter Ski Trip',
          description: 'Insulated outerwear and cold-weather accessories.',
          type: TripType.winter,
          climate: Climate.cold,
          items: [
            _item('Winter coat', PackingCategory.clothing, weightGrams: 1300, essential: true),
            _item('Thermal underwear', PackingCategory.clothing, quantity: 2, weightGrams: 300, essential: true),
            _item('Wool socks', PackingCategory.clothing, quantity: 4, weightGrams: 90),
            _item('Gloves', PackingCategory.clothing, weightGrams: 220, essential: true),
            _item('Beanie hat', PackingCategory.clothing, weightGrams: 100),
            _item('Lip balm', PackingCategory.toiletries, weightGrams: 30),
            _item('Hand warmers', PackingCategory.misc, quantity: 4, weightGrams: 60),
          ],
        ),
      ];
}

class SmartSuggestionsEngine {
  static List<PackingItem> suggestForTrip(Trip trip) {
    final existing = trip.items.map((e) => e.name.toLowerCase()).toSet();
    final suggestions = <PackingItem>[];

    void addIfMissing(
      String name,
      PackingCategory category, {
      int quantity = 1,
      int weightGrams = 100,
      bool essential = false,
    }) {
      if (!existing.contains(name.toLowerCase())) {
        suggestions.add(_item(
          name,
          category,
          quantity: quantity,
          weightGrams: weightGrams,
          essential: essential,
        ));
      }
    }

    // Core essentials
    addIfMissing('Phone charger', PackingCategory.electronics, weightGrams: 120, essential: true);
    addIfMissing('Toothbrush & toothpaste', PackingCategory.toiletries, weightGrams: 110, essential: true);
    addIfMissing('Wallet & ID', PackingCategory.documents, weightGrams: 100, essential: true);

    // Duration scaling
    final days = trip.durationDays;
    addIfMissing(
      'Underwear',
      PackingCategory.clothing,
      quantity: (days + 1).clamp(2, 10),
      weightGrams: 50,
      essential: true,
    );
    addIfMissing(
      'Socks',
      PackingCategory.clothing,
      quantity: (days + 1).clamp(2, 10),
      weightGrams: 40,
    );
    if (days >= 5) {
      addIfMissing('Laundry bag', PackingCategory.misc, weightGrams: 90);
    }

    // Climate rules
    switch (trip.climate) {
      case Climate.hot:
        addIfMissing('Sunscreen SPF 50', PackingCategory.toiletries, weightGrams: 200, essential: true);
        addIfMissing('Sunglasses', PackingCategory.misc, weightGrams: 50);
        addIfMissing('Reusable water bottle', PackingCategory.gear, weightGrams: 220);
        break;
      case Climate.cold:
        addIfMissing('Warm jacket', PackingCategory.clothing, weightGrams: 1000, essential: true);
        addIfMissing('Gloves & beanie', PackingCategory.clothing, weightGrams: 250);
        addIfMissing('Lip balm', PackingCategory.toiletries, weightGrams: 30);
        break;
      case Climate.rainy:
        addIfMissing('Compact umbrella', PackingCategory.gear, weightGrams: 300, essential: true);
        addIfMissing('Rain jacket', PackingCategory.clothing, weightGrams: 350, essential: true);
        addIfMissing('Waterproof pouch', PackingCategory.misc, weightGrams: 80);
        break;
      case Climate.mild:
        addIfMissing('Light layer / cardigan', PackingCategory.clothing, weightGrams: 400);
        break;
    }

    // Trip type rules
    if (trip.type == TripType.international) {
      addIfMissing('Passport', PackingCategory.documents, weightGrams: 50, essential: true);
      addIfMissing('Travel adapter', PackingCategory.electronics, weightGrams: 150, essential: true);
    } else if (trip.type == TripType.business) {
      addIfMissing('Laptop & charger', PackingCategory.electronics, weightGrams: 1600, essential: true);
      addIfMissing('Power bank', PackingCategory.electronics, weightGrams: 250);
    } else if (trip.type == TripType.camping) {
      addIfMissing('First aid kit', PackingCategory.medicine, weightGrams: 300, essential: true);
      addIfMissing('Flashlight / Headlamp', PackingCategory.gear, weightGrams: 120, essential: true);
    }

    return suggestions;
  }

  /// Generates a complete, deduplicated offline packing list for [trip]
  /// by combining the matching template with essentials, duration scaling,
  /// and weather rules.
  static List<PackingItem> generateListForTrip(Trip trip) {
    final merged = <String, PackingItem>{};

    void mergeItem(PackingItem item) {
      final key = item.name.trim().toLowerCase();
      final existing = merged[key];
      if (existing == null) {
        merged[key] = item.copyWith(id: _uuid.v4(), isPacked: false);
      } else {
        merged[key] = existing.copyWith(
          quantity: item.quantity > existing.quantity
              ? item.quantity
              : existing.quantity,
          isEssential: existing.isEssential || item.isEssential,
        );
      }
    }

    // 1. Base items from matching template
    final templates = PrebuiltTemplates.all();
    final match = templates.where((t) => t.type == trip.type).toList();
    if (match.isNotEmpty) {
      for (final item in match.first.items) {
        mergeItem(item);
      }
    }

    // 2. Merge smart suggestions (essentials, duration, weather, trip type)
    final suggested = suggestForTrip(trip.copyWith(items: const []));
    for (final item in suggested) {
      mergeItem(item);
    }

    return merged.values.toList();
  }

  /// Calculates a sensible positive quantity for an item based on trip
  /// duration while keeping one-time essentials at 1.
  static int scaleQuantityForDuration({
    required String itemName,
    required PackingCategory category,
    required int baseQuantity,
    required int durationDays,
  }) {
    final safeBase = baseQuantity < 1 ? 1 : baseQuantity;
    final days = durationDays < 1 ? 1 : durationDays;
    final lower = itemName.toLowerCase();

    const oneTimeKeywords = [
      'passport',
      'charger',
      'adapter',
      'wallet',
      'id',
      'laptop',
      'first aid',
      'toothbrush',
      'headlamp',
      'flashlight',
      'umbrella',
      'sunglasses',
      'bottle',
      'daypack',
      'boots',
      'jacket',
      'coat',
      'laundry bag',
    ];
    if (oneTimeKeywords.any(lower.contains)) {
      return 1;
    }

    if (lower.contains('underwear') || lower.contains('sock')) {
      return (days + 1).clamp(safeBase, 14);
    }
    if (category == PackingCategory.clothing &&
        (lower.contains('shirt') || lower.contains('top') || lower.contains('tee'))) {
      return days.clamp(safeBase, 10);
    }
    return safeBase;
  }
}
