import 'dart:async';
import 'package:bloc/bloc.dart';

import '../../models/durations.dart';
import '../../services/audio_service.dart';
import '../../services/storage_service.dart';
import 'timer_event.dart';
import 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  final StorageService storageService;
  final AudioService audioService;
  Timer? _ticker;

  TimerBloc({
    required this.storageService,
    required this.audioService,
  }) : super(const TimerState()) {
    on<LoadTimerSettings>(_onLoadTimerSettings);
    on<StartTimer>(_onStartTimer);
    on<PauseTimer>(_onPauseTimer);
    on<StopTimer>(_onStopTimer);
    on<TimerTicked>(_onTimerTicked);
    on<SetTimerMode>(_onSetTimerMode);
    on<SaveTimerDurations>(_onSaveTimerDurations);
    on<HandleSessionComplete>(_onHandleSessionComplete);
  }

  void _onLoadTimerSettings(LoadTimerSettings event, Emitter<TimerState> emit) {
    final saved = storageService.loadJSON('durations', null);
    DurationsSettings durations = const DurationsSettings();
    if (saved != null && saved is Map<String, dynamic>) {
      durations = DurationsSettings.fromJson(saved);
    }
    final updatedState = state.copyWith(durations: durations);
    final initialSecs = updatedState.totalSecondsForMode(updatedState.mode);
    emit(updatedState.copyWith(remainingSeconds: initialSecs));
  }

  void _onStartTimer(StartTimer event, Emitter<TimerState> emit) {
    if (state.isRunning) return;
    _ticker?.cancel();
    emit(state.copyWith(isRunning: true));

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      add(TimerTicked(state.remainingSeconds - 1));
    });
  }

  void _onPauseTimer(PauseTimer event, Emitter<TimerState> emit) {
    _ticker?.cancel();
    emit(state.copyWith(isRunning: false));
  }

  void _onStopTimer(StopTimer event, Emitter<TimerState> emit) {
    _ticker?.cancel();
    final resetSecs = state.totalSecondsForCurrentMode;
    emit(state.copyWith(
      isRunning: false,
      remainingSeconds: resetSecs,
    ));
  }

  void _onTimerTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (!state.isRunning) return;

    if (event.remainingSeconds > 0) {
      emit(state.copyWith(remainingSeconds: event.remainingSeconds));
    } else {
      _ticker?.cancel();
      add(const HandleSessionComplete());
    }
  }

  void _onSetTimerMode(SetTimerMode event, Emitter<TimerState> emit) {
    _ticker?.cancel();
    final newSecs = state.totalSecondsForMode(event.mode);
    emit(state.copyWith(
      isRunning: false,
      mode: event.mode,
      remainingSeconds: newSecs,
    ));
  }

  void _onSaveTimerDurations(SaveTimerDurations event, Emitter<TimerState> emit) {
    if (event.pomodoro < 1 || event.pomodoro > 90 ||
        event.shortBreak < 1 || event.shortBreak > 90 ||
        event.longBreak < 1 || event.longBreak > 90) {
      emit(state.copyWith(
        settingsError: 'Durations must be whole numbers between 1 and 90 minutes.',
      ));
      return;
    }

    final newDurations = DurationsSettings(
      pomodoro: event.pomodoro,
      shortBreak: event.shortBreak,
      longBreak: event.longBreak,
    );

    storageService.saveJSON('durations', newDurations.toJson());

    final newState = state.copyWith(
      durations: newDurations,
      settingsError: '',
    );

    final updatedSecs = state.isRunning
        ? state.remainingSeconds
        : newState.totalSecondsForMode(newState.mode);

    emit(newState.copyWith(remainingSeconds: updatedSecs));
  }

  void _onHandleSessionComplete(HandleSessionComplete event, Emitter<TimerState> emit) {
    _ticker?.cancel();
    audioService.playNotificationSound();

    final finishedMode = state.mode;
    String nextMode = 'pomodoro';
    int nextCompletedCount = state.completedPomodoros;

    if (finishedMode == 'pomodoro') {
      nextCompletedCount += 1;
      nextMode = (nextCompletedCount % 4 == 0) ? 'long' : 'short';
      _incrementDailySession();
    } else {
      nextMode = 'pomodoro';
    }

    final nextSecs = state.totalSecondsForMode(nextMode);

    emit(state.copyWith(
      isRunning: false,
      completedPomodoros: nextCompletedCount,
      mode: nextMode,
      remainingSeconds: nextSecs,
    ));
  }

  void _incrementDailySession() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final record = storageService.loadJSON('dailySessions', {'date': today, 'count': 0});
    int currentCount = 0;
    if (record is Map && record['date'] == today) {
      currentCount = (record['count'] as num?)?.toInt() ?? 0;
    }
    storageService.saveJSON('dailySessions', {'date': today, 'count': currentCount + 1});
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
