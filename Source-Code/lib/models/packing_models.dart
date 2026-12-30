// ignore: deprecated_member_use
import 'package:flutter/material.dart';

enum PackingCategory {
  clothing('Clothing', Icons.checkroom_outlined, Color(0xFF0D7C66)),
  toiletries('Toiletries', Icons.soap_outlined, Color(0xFF0284C7)),
  documents('Documents', Icons.badge_outlined, Color(0xFFD97706)),
  electronics('Electronics', Icons.devices_outlined, Color(0xFF7C3AED)),
  medicine('Medicines', Icons.medication_outlined, Color(0xFFDC2626)),
  firstAid('First Aid', Icons.medical_services_outlined, Color(0xFFE11D48)),
  travelEssentials('Travel Essentials', Icons.luggage_outlined, Color(0xFF0F766E)),
  gear('Gear', Icons.backpack_outlined, Color(0xFF4F46E5)),
  misc('Misc', Icons.category_outlined, Color(0xFF475569));

  const PackingCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static PackingCategory fromName(String name) {
    return PackingCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => PackingCategory.misc,
    );
  }
}

enum TripType {
  weekend('Weekend', Icons.weekend_outlined, 'Short 2–3 day getaway'),
  trekking('Trekking', Icons.terrain_outlined, 'Trails, camping & outdoor gear'),
  business('Business', Icons.work_outline, 'Work travel, laptop & formal wear'),
  custom('Custom', Icons.tune_outlined, 'Build your own packing list'),
  beach('Beach', Icons.beach_access_outlined, 'Sun, swim & coastal essentials'),
  camping('Camping', Icons.forest_outlined, 'Overnight camp & survival gear'),
  international('International', Icons.flight_takeoff_outlined, 'Passport, adapters & long-haul'),
  winter('Winter Ski', Icons.ac_unit_outlined, 'Cold-weather & snow gear');

  const TripType(this.label, this.icon, this.description);
  final String label;
  final IconData icon;
  final String description;

  static TripType fromName(String name) {
    return TripType.values.firstWhere(
      (t) => t.name == name,
      orElse: () => TripType.weekend,
    );
  }
}

enum Climate {
  hot('Hot', Icons.wb_sunny_outlined, 'Warm & sunny; pack light & sun protection'),
  cold('Cold', Icons.ac_unit_outlined, 'Chilly or freezing; pack warm layers'),
  rainy('Rainy', Icons.umbrella_outlined, 'Wet weather; pack waterproof gear'),
  mild('Mild', Icons.cloud_outlined, 'Moderate temperatures; pack versatile layers');

  const Climate(this.label, this.icon, this.description);
  final String label;
  final IconData icon;
  final String description;

  static Climate fromName(String name) {
    return Climate.values.firstWhere(
      (c) => c.name == name,
      orElse: () => Climate.mild,
    );
  }
}

class PackingItem {
  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.quantity = 1,
    this.weightGrams = 0,
    this.isPacked = false,
    this.isEssential = false,
    this.notes = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now() {
    validate();
  }

  final String id;
  final String name;
  final PackingCategory category;
  final int quantity;
  final int weightGrams;
  final bool isPacked;
  final bool isEssential;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  void validate() {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'PackingItem id cannot be empty');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'PackingItem name cannot be empty');
    }
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Quantity must be >= 1');
    }
    if (weightGrams < 0) {
      throw ArgumentError.value(
          weightGrams, 'weightGrams', 'Weight cannot be negative');
    }
  }

  int get totalWeightGrams => weightGrams * quantity;

  PackingItem copyWith({
    String? id,
    String? name,
    PackingCategory? category,
    int? quantity,
    int? weightGrams,
    bool? isPacked,
    bool? isEssential,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PackingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      weightGrams: weightGrams ?? this.weightGrams,
      isPacked: isPacked ?? this.isPacked,
      isEssential: isEssential ?? this.isEssential,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'quantity': quantity,
        'weightGrams': weightGrams,
        'isPacked': isPacked,
        'isEssential': isEssential,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PackingItem.fromJson(Map<String, dynamic> json) => PackingItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: PackingCategory.fromName(json['category'] as String? ?? 'misc'),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        weightGrams: (json['weightGrams'] as num?)?.toInt() ?? 0,
        isPacked: json['isPacked'] as bool? ?? false,
        isEssential: json['isEssential'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );
}

class ForgottenItem {
  ForgottenItem({
    required this.id,
    required this.tripId,
    required this.name,
    required this.category,
    this.quantity = 1,
    this.notes = '',
    this.isResolved = false,
    DateTime? createdAt,
    this.resolvedAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    validate();
  }

  final String id;
  final String tripId;
  final String name;
  final PackingCategory category;
  final int quantity;
  final String notes;
  final bool isResolved;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  void validate() {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'ForgottenItem id cannot be empty');
    }
    if (tripId.trim().isEmpty) {
      throw ArgumentError.value(
          tripId, 'tripId', 'ForgottenItem tripId cannot be empty');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(
          name, 'name', 'ForgottenItem name cannot be empty');
    }
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Quantity must be >= 1');
    }
  }

  ForgottenItem copyWith({
    String? id,
    String? tripId,
    String? name,
    PackingCategory? category,
    int? quantity,
    String? notes,
    bool? isResolved,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) {
    return ForgottenItem(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      isResolved: isResolved ?? this.isResolved,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'name': name,
        'category': category.name,
        'quantity': quantity,
        'notes': notes,
        'isResolved': isResolved,
        'createdAt': createdAt.toIso8601String(),
        'resolvedAt': resolvedAt?.toIso8601String(),
      };

  factory ForgottenItem.fromJson(Map<String, dynamic> json) => ForgottenItem(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        name: json['name'] as String,
        category: PackingCategory.fromName(json['category'] as String? ?? 'misc'),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        notes: json['notes'] as String? ?? '',
        isResolved: json['isResolved'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        resolvedAt: json['resolvedAt'] != null
            ? DateTime.parse(json['resolvedAt'] as String)
            : null,
      );
}

class Trip {
  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.type = TripType.weekend,
    this.climate = Climate.mild,
    this.travelers = 1,
    this.weightLimitKg = 20.0,
    this.items = const [],
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now() {
    validate();
  }

  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final TripType type;
  final Climate climate;
  final int travelers;
  final double weightLimitKg;
  final List<PackingItem> items;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  void validate() {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Trip id cannot be empty');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Trip name cannot be empty');
    }
    if (destination.trim().isEmpty) {
      throw ArgumentError.value(
          destination, 'destination', 'Destination cannot be empty');
    }
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('endDate cannot be before startDate');
    }
    if (travelers < 1) {
      throw ArgumentError.value(travelers, 'travelers', 'Travelers must be >= 1');
    }
    if (weightLimitKg <= 0) {
      throw ArgumentError.value(
          weightLimitKg, 'weightLimitKg', 'Weight limit must be > 0');
    }
  }

  int get durationDays {
    final diff = endDate.difference(startDate).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  int get packedCount => items.where((i) => i.isPacked).length;

  double get progress => items.isEmpty ? 0.0 : packedCount / items.length;

  int get totalWeightGrams =>
      items.fold(0, (sum, item) => sum + item.totalWeightGrams);

  double get totalWeightKg => totalWeightGrams / 1000.0;

  Trip copyWith({
    String? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    TripType? type,
    Climate? climate,
    int? travelers,
    double? weightLimitKg,
    List<PackingItem>? items,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      climate: climate ?? this.climate,
      travelers: travelers ?? this.travelers,
      weightLimitKg: weightLimitKg ?? this.weightLimitKg,
      items: items ?? this.items,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'type': type.name,
        'climate': climate.name,
        'travelers': travelers,
        'weightLimitKg': weightLimitKg,
        'items': items.map((e) => e.toJson()).toList(),
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        name: json['name'] as String,
        destination: json['destination'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        type: TripType.fromName(json['type'] as String? ?? 'weekend'),
        climate: Climate.fromName(json['climate'] as String? ?? 'mild'),
        travelers: (json['travelers'] as num?)?.toInt() ?? 1,
        weightLimitKg: (json['weightLimitKg'] as num?)?.toDouble() ?? 20.0,
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => PackingItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );
}

class PackingTemplate {
  const PackingTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.climate,
    required this.items,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String description;
  final TripType type;
  final Climate climate;
  final List<PackingItem> items;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'type': type.name,
        'climate': climate.name,
        'items': items.map((e) => e.toJson()).toList(),
        'isCustom': isCustom,
      };

  factory PackingTemplate.fromJson(Map<String, dynamic> json) =>
      PackingTemplate(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        type: TripType.fromName(json['type'] as String? ?? 'weekend'),
        climate: Climate.fromName(json['climate'] as String? ?? 'mild'),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => PackingItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        isCustom: json['isCustom'] as bool? ?? false,
      );
}
