abstract class TimerEvent {
  const TimerEvent();
}

class LoadTimerSettings extends TimerEvent {
  const LoadTimerSettings();
}

class StartTimer extends TimerEvent {
  const StartTimer();
}

class PauseTimer extends TimerEvent {
  const PauseTimer();
}

class StopTimer extends TimerEvent {
  const StopTimer();
}

class TimerTicked extends TimerEvent {
  final int remainingSeconds;
  const TimerTicked(this.remainingSeconds);
}

class SetTimerMode extends TimerEvent {
  final String mode;
  const SetTimerMode(this.mode);
}

class SaveTimerDurations extends TimerEvent {
  final int pomodoro;
  final int shortBreak;
  final int longBreak;

  const SaveTimerDurations({
    required this.pomodoro,
    required this.shortBreak,
    required this.longBreak,
  });
}

class HandleSessionComplete extends TimerEvent {
  const HandleSessionComplete();
}
