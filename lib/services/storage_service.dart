import 'dart:convert';
import 'package:universal_web/web.dart' as web;

class StorageService {
  static const String prefix = 'missionControl:';

  static dynamic loadJSON(String key, dynamic fallback) {
    try {
      final raw = web.window.localStorage.getItem('$prefix$key');
      if (raw == null || raw.isEmpty) return fallback;
      return jsonDecode(raw);
    } catch (e) {
      return fallback;
    }
  }

  static bool saveJSON(String key, dynamic value) {
    try {
      web.window.localStorage.setItem('$prefix$key', jsonEncode(value));
      return true;
    } catch (e) {
      return false;
    }
  }
}
