import '../../models/durations.dart';

class TimerState {
  final DurationsSettings durations;
  final String mode; // 'pomodoro', 'short', 'long'
  final int remainingSeconds;
  final bool isRunning;
  final int completedPomodoros;
  final String settingsError;

  const TimerState({
    this.durations = const DurationsSettings(),
    this.mode = 'pomodoro',
    this.remainingSeconds = 1500, // 25 min default
    this.isRunning = false,
    this.completedPomodoros = 0,
    this.settingsError = '',
  });

  int get totalSecondsForCurrentMode => totalSecondsForMode(mode);

  int totalSecondsForMode(String targetMode) {
    switch (targetMode) {
      case 'short':
        return durations.shortBreak * 60;
      case 'long':
        return durations.longBreak * 60;
      case 'pomodoro':
      default:
        return durations.pomodoro * 60;
    }
  }

  TimerState copyWith({
    DurationsSettings? durations,
    String? mode,
    int? remainingSeconds,
    bool? isRunning,
    int? completedPomodoros,
    String? settingsError,
  }) {
    return TimerState(
      durations: durations ?? this.durations,
      mode: mode ?? this.mode,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      settingsError: settingsError ?? this.settingsError,
    );
  }
}
