import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first, schema-versioned local database service for GroomGo.
///
/// Backed by [SharedPreferences] (Android persistent XML store / Web
/// localStorage) so all collections work reliably offline across Android, Web,
/// and automated tests with zero native SQLite setup friction.
class LocalDatabaseService {
  static const int currentSchemaVersion = 1;
  static const String schemaVersionKey = 'groomgo_db_schema_version';

  static const String petsKey = 'groomgo_pets_v1';
  static const String bookingsKey = 'groomgo_bookings_v1';
  static const String schedulesKey = 'groomgo_recurring_v1';
  static const String packagesKey = 'groomgo_packages_v1';
  static const String photosKey = 'groomgo_photos_v1';
  static const String notificationsKey = 'groomgo_notifications_v1';
  static const String notificationPrefsKey = 'groomgo_notification_prefs_v1';
  static const String addressesKey = 'groomgo_addresses_v1';
  static const String themeModeKey = 'groomgo_theme_mode_v1';

  Future<void> ensureSchema() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final version = prefs.getInt(schemaVersionKey);
      if (version == null || version < currentSchemaVersion) {
        await prefs.setInt(schemaVersionKey, currentSchemaVersion);
      }
    } catch (_) {
      // Ignore storage errors in restricted environments.
    }
  }

  Future<List<Map<String, dynamic>>?> readCollection(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCollection(
    String key,
    List<Map<String, dynamic>> records,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(records));
    } catch (_) {
      // Ignore storage errors in restricted environments.
    }
  }

  Future<String?> readString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {
      // Ignore storage errors in restricted environments.
    }
  }

  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in [
        petsKey,
        bookingsKey,
        schedulesKey,
        packagesKey,
        photosKey,
        notificationsKey,
        notificationPrefsKey,
        addressesKey,
        themeModeKey,
      ]) {
        await prefs.remove(key);
      }
    } catch (_) {
      // Ignore storage errors.
    }
  }
}
