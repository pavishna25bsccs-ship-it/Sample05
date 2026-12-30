import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/packing_models.dart';

class StorageService {
  static const _tripsKey = 'packsmart_trips_v1';
  static const _templatesKey = 'packsmart_custom_templates_v1';
  static const _forgottenKey = 'packsmart_forgotten_items_v1';
  static const _themeModeKey = 'packsmart_theme_mode_v1';
  static const _usePoundsKey = 'packsmart_use_pounds_v1';

  Future<List<Trip>> loadTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tripsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(trips.map((e) => e.toJson()).toList());
    await prefs.setString(_tripsKey, raw);
  }

  Future<List<PackingTemplate>> loadCustomTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_templatesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PackingTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCustomTemplates(List<PackingTemplate> templates) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(templates.map((e) => e.toJson()).toList());
    await prefs.setString(_templatesKey, raw);
  }

  Future<List<ForgottenItem>> loadForgottenItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_forgottenKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ForgottenItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveForgottenItems(List<ForgottenItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_forgottenKey, raw);
  }

  Future<String> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  Future<bool> loadUsePounds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_usePoundsKey) ?? false;
  }

  Future<void> saveUsePounds(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_usePoundsKey, value);
  }

  Future<String> exportBackupJson() async {
    final trips = await loadTrips();
    final templates = await loadCustomTemplates();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'PackSmart',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'trips': trips.map((e) => e.toJson()).toList(),
      'customTemplates': templates.map((e) => e.toJson()).toList(),
    });
  }

  Future<int> importBackupJson(String jsonString) async {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    final tripsList = (map['trips'] as List<dynamic>? ?? [])
        .map((e) => Trip.fromJson(e as Map<String, dynamic>))
        .toList();
    final templatesList = (map['customTemplates'] as List<dynamic>? ?? [])
        .map((e) => PackingTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
    await saveTrips(tripsList);
    await saveCustomTemplates(templatesList);
    return tripsList.length;
  }
}
