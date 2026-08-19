import 'package:bloc_test/bloc_test.dart';
import 'package:mission_control_jaspr/bloc/timer/timer_bloc.dart';
import 'package:mission_control_jaspr/bloc/timer/timer_event.dart';
import 'package:mission_control_jaspr/bloc/timer/timer_state.dart';
import 'package:mission_control_jaspr/models/durations.dart';
import 'package:test/test.dart';

import '../mocks/mock_services.dart';

void main() {
  group('TimerBloc', () {
    late MockStorageService mockStorage;
    late MockAudioService mockAudio;

    setUp(() {
      mockStorage = MockStorageService();
      mockAudio = MockAudioService();
    });

    test('initial state defaults to 25 min pomodoro mode', () {
      final bloc = TimerBloc(storageService: mockStorage, audioService: mockAudio);
      expect(bloc.state.mode, equals('pomodoro'));
      expect(bloc.state.remainingSeconds, equals(1500));
      expect(bloc.state.isRunning, isFalse);
      expect(bloc.state.completedPomodoros, equals(0));
      bloc.close();
    });

    blocTest<TimerBloc, TimerState>(
      'loads duration settings from storage on LoadTimerSettings',
      setUp: () {
        mockStorage.saveJSON('durations', {
          'pomodoro': 30,
          'short': 10,
          'long': 20,
        });
      },
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) => bloc.add(const LoadTimerSettings()),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.durations.pomodoro, 'pomodoro', 30)
            .having((s) => s.durations.shortBreak, 'shortBreak', 10)
            .having((s) => s.durations.longBreak, 'longBreak', 20)
            .having((s) => s.remainingSeconds, 'remainingSeconds', 1800), // 30 * 60
      ],
    );

    blocTest<TimerBloc, TimerState>(
      'switches timer mode to short break and resets remaining seconds',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) => bloc.add(const SetTimerMode('short')),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.mode, 'mode', 'short')
            .having((s) => s.remainingSeconds, 'remainingSeconds', 300) // 5 * 60
            .having((s) => s.isRunning, 'isRunning', isFalse),
      ],
    );

    blocTest<TimerBloc, TimerState>(
      'starts and pauses timer',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) {
        bloc.add(const StartTimer());
        bloc.add(const PauseTimer());
      },
      expect: () => [
        isA<TimerState>().having((s) => s.isRunning, 'isRunning', isTrue),
        isA<TimerState>().having((s) => s.isRunning, 'isRunning', isFalse),
      ],
    );

    blocTest<TimerBloc, TimerState>(
      'resets timer on StopTimer',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      seed: () => const TimerState(remainingSeconds: 120, isRunning: true),
      act: (bloc) => bloc.add(const StopTimer()),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.isRunning, 'isRunning', isFalse)
            .having((s) => s.remainingSeconds, 'remainingSeconds', 1500),
      ],
    );

    blocTest<TimerBloc, TimerState>(
      'emits error when saving invalid duration bounds',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) => bloc.add(const SaveTimerDurations(pomodoro: 0, shortBreak: 5, longBreak: 15)),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.settingsError, 'settingsError', 'Durations must be whole numbers between 1 and 90 minutes.'),
      ],
    );

    blocTest<TimerBloc, TimerState>(
      'saves valid durations and updates state',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) => bloc.add(const SaveTimerDurations(pomodoro: 45, shortBreak: 10, longBreak: 25)),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.durations.pomodoro, 'pomodoro', 45)
            .having((s) => s.settingsError, 'settingsError', isEmpty)
            .having((s) => s.remainingSeconds, 'remainingSeconds', 2700), // 45 * 60
      ],
      verify: (_) {
        expect(mockStorage.data.containsKey('durations'), isTrue);
      },
    );

    blocTest<TimerBloc, TimerState>(
      'plays audio sound and cycles to short break on pomodoro completion',
      build: () => TimerBloc(storageService: mockStorage, audioService: mockAudio),
      act: (bloc) => bloc.add(const HandleSessionComplete()),
      expect: () => [
        isA<TimerState>()
            .having((s) => s.completedPomodoros, 'completedPomodoros', 1)
            .having((s) => s.mode, 'mode', 'short')
            .having((s) => s.remainingSeconds, 'remainingSeconds', 300),
      ],
      verify: (_) {
        expect(mockAudio.playSoundCount, equals(1));
      },
    );
  });
}
