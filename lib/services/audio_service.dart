import 'package:universal_web/web.dart' as web;

abstract class AudioService {
  void playNotificationSound();
}

class WebAudioService implements AudioService {
  web.AudioContext? _audioContext;

  @override
  void playNotificationSound() {
    try {
      _audioContext ??= web.AudioContext();
      final context = _audioContext!;
      final oscillator = context.createOscillator();
      final gain = context.createGain();

      oscillator.type = 'sine';
      oscillator.frequency.value = 660;

      final now = context.currentTime;
      gain.gain.setValueAtTime(0.15, now);
      gain.gain.exponentialRampToValueAtTime(0.001, now + 0.6);

      oscillator.connect(gain);
      gain.connect(context.destination);

      oscillator.start();
      oscillator.stop(now + 0.6);
    } catch (_) {
      // Fail silently if Web Audio is restricted or unsupported
    }
  }
}
