import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Simple SharedPreferences-backed JSON storage for ParkSpot demo data.
/// Handles missing/corrupt storage safely by returning null.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String locationsKey = 'parkspot_locations_v1';
  static const String slotsKey = 'parkspot_slots_v1';
  static const String bookingsKey = 'parkspot_bookings_v1';
  static const String seededKey = 'parkspot_seeded_v1';

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  bool get isSeeded => _prefs.getBool(seededKey) ?? false;

  Future<void> markSeeded() => _prefs.setBool(seededKey, true);

  Future<void> saveJsonList(String key, List<Map<String, dynamic>> items) async {
    final encoded = jsonEncode(items);
    await _prefs.setString(key, encoded);
  }

  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(String key) => _prefs.remove(key);
}
