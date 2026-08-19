import 'dart:convert';
import 'package:universal_web/web.dart' as web;

abstract class StorageService {
  dynamic loadJSON(String key, dynamic fallback);
  bool saveJSON(String key, dynamic value);
}

class WebStorageService implements StorageService {
  static const String prefix = 'missionControl:';

  @override
  dynamic loadJSON(String key, dynamic fallback) {
    try {
      final raw = web.window.localStorage.getItem('$prefix$key');
      if (raw == null || raw.isEmpty) return fallback;
      return jsonDecode(raw);
    } catch (e) {
      return fallback;
    }
  }

  @override
  bool saveJSON(String key, dynamic value) {
    try {
      web.window.localStorage.setItem('$prefix$key', jsonEncode(value));
      return true;
    } catch (e) {
      return false;
    }
  }
}
