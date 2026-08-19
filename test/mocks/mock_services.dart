import 'package:mission_control_jaspr/services/audio_service.dart';
import 'package:mission_control_jaspr/services/storage_service.dart';

class MockStorageService implements StorageService {
  final Map<String, dynamic> data = {};

  @override
  dynamic loadJSON(String key, dynamic fallback) {
    if (!data.containsKey(key)) return fallback;
    return data[key];
  }

  @override
  bool saveJSON(String key, dynamic value) {
    data[key] = value;
    return true;
  }
}

class MockAudioService implements AudioService {
  int playSoundCount = 0;

  @override
  void playNotificationSound() {
    playSoundCount++;
  }
}
