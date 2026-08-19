import 'dart:async';
import 'dart:math' as math;
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../models/durations.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

class TimerPanel extends StatefulComponent {
  const TimerPanel({super.key});

  @override
  State<TimerPanel> createState() => _TimerPanelState();
}

class _TimerPanelState extends State<TimerPanel> {
  static const double ringRadius = 98.0;
  static final double ringCircumference = 2 * math.pi * ringRadius;

  late DurationsSettings _durations;
  String _mode = 'pomodoro'; // 'pomodoro', 'short', 'long'
  late int _remainingSeconds;
  bool _isRunning = false;
  int _completedPomodoros = 0;
  Timer? _timer;

  late int _inputPomodoro;
  late int _inputShort;
  late int _inputLong;
  String _settingsError = '';

  @override
  void initState() {
    super.initState();
    final saved = StorageService.loadJSON('durations', null);
    if (saved != null && saved is Map<String, dynamic>) {
      _durations = DurationsSettings.fromJson(saved);
    } else {
      _durations = const DurationsSettings();
    }
    _inputPomodoro = _durations.pomodoro;
    _inputShort = _durations.shortBreak;
    _inputLong = _durations.longBreak;
    _remainingSeconds = _totalSecondsForMode(_mode);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _totalSecondsForMode(String mode) {
    switch (mode) {
      case 'short':
        return _durations.shortBreak * 60;
      case 'long':
        return _durations.longBreak * 60;
      case 'pomodoro':
      default:
        return _durations.pomodoro * 60;
    }
  }

  void _setMode(String newMode) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _mode = newMode;
      _remainingSeconds = _totalSecondsForMode(newMode);
    });
  }

  void _startTimer() {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds -= 1;
        });
      } else {
        _timer?.cancel();
        _handleSessionComplete();
      }
    });
  }

  void _pauseTimer() {
    if (!_isRunning) return;
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSecondsForMode(_mode);
    });
  }

  void _handleSessionComplete() {
    AudioService.playNotificationSound();
    final finishedMode = _mode;

    String nextMode = 'pomodoro';
    int nextCompletedCount = _completedPomodoros;

    if (finishedMode == 'pomodoro') {
      nextCompletedCount += 1;
      nextMode = (nextCompletedCount % 4 == 0) ? 'long' : 'short';
      _incrementDailySession();
    } else {
      nextMode = 'pomodoro';
    }

    setState(() {
      _isRunning = false;
      _completedPomodoros = nextCompletedCount;
      _mode = nextMode;
      _remainingSeconds = _totalSecondsForMode(nextMode);
    });
  }

  void _incrementDailySession() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final record = StorageService.loadJSON('dailySessions', {'date': today, 'count': 0});
    int currentCount = 0;
    if (record is Map && record['date'] == today) {
      currentCount = (record['count'] as num?)?.toInt() ?? 0;
    }
    StorageService.saveJSON('dailySessions', {'date': today, 'count': currentCount + 1});
  }

  void _saveSettings() {
    if (_inputPomodoro < 1 || _inputPomodoro > 90 ||
        _inputShort < 1 || _inputShort > 90 ||
        _inputLong < 1 || _inputLong > 90) {
      setState(() {
        _settingsError = 'Durations must be whole numbers between 1 and 90 minutes.';
      });
      return;
    }

    final newSettings = DurationsSettings(
      pomodoro: _inputPomodoro,
      shortBreak: _inputShort,
      longBreak: _inputLong,
    );

    StorageService.saveJSON('durations', newSettings.toJson());

    setState(() {
      _durations = newSettings;
      _settingsError = '';
      if (!_isRunning) {
        _remainingSeconds = _totalSecondsForMode(_mode);
      }
    });
  }

  String _formatTime(int totalSecs) {
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Component build(BuildContext context) {
    final totalSecs = _totalSecondsForMode(_mode);
    final progressFraction = totalSecs > 0 ? _remainingSeconds / totalSecs : 0.0;
    final strokeDashoffset = ringCircumference * (1.0 - progressFraction);

    String sessionLabel = '';
    if (_mode == 'pomodoro') {
      final cycleInBlock = (_completedPomodoros % 4) + 1;
      sessionLabel = 'Mission $cycleInBlock of 4';
    } else if (_mode == 'short') {
      sessionLabel = 'Short Break';
    } else {
      sessionLabel = 'Long Break';
    }

    return div(classes: 'col-12 col-lg-6', [
      section(
        classes: 'panel card bg-body-tertiary border-0 rounded-4 p-4 p-md-5 h-100 d-flex flex-column align-items-center text-center',
        attributes: {'aria-labelledby': 'timer-heading'},
        [
          h2(id: 'timer-heading', classes: 'visually-hidden', [Component.text('Focus timer')]),

          // Mode tabs
          div(classes: 'nav nav-pills mode-tabs mb-4', attributes: {'role': 'tablist', 'aria-label': 'Timer mode'}, [
            button(
              type: ButtonType.button,
              classes: 'nav-link mode-tab ${_mode == 'pomodoro' ? 'is-active' : ''}',
              onClick: () => _setMode('pomodoro'),
              [Component.text('Pomodoro')],
            ),
            button(
              type: ButtonType.button,
              classes: 'nav-link mode-tab ${_mode == 'short' ? 'is-active' : ''}',
              onClick: () => _setMode('short'),
              [Component.text('Short Break')],
            ),
            button(
              type: ButtonType.button,
              classes: 'nav-link mode-tab ${_mode == 'long' ? 'is-active' : ''}',
              onClick: () => _setMode('long'),
              [Component.text('Long Break')],
            ),
          ]),

          // Circular timer
          div(id: 'timer-panel', classes: 'timer-ring-wrap mb-2', [
            svg(
              [
                circle([], classes: 'timer-ring__track', cx: '110', cy: '110', r: '98'),
                circle(
                  [],
                  id: 'ring-progress',
                  classes: 'timer-ring__progress',
                  cx: '110',
                  cy: '110',
                  r: '98',
                  styles: Styles(
                    raw: {
                      'stroke-dasharray': ringCircumference.toStringAsFixed(2),
                      'stroke-dashoffset': strokeDashoffset.toStringAsFixed(2),
                    },
                  ),
                ),
              ],
              classes: 'timer-ring',
              width: 220.px,
              height: 220.px,
              viewBox: '0 0 220 220',
              attributes: {'aria-hidden': 'true'},
            ),
            div(id: 'timer-display', classes: 'timer-display', [
              Component.text(_formatTime(_remainingSeconds)),
            ]),
          ]),

          p(id: 'session-counter', classes: 'session-counter text-subtle mb-4', [
            Component.text(sessionLabel),
          ]),

          // Controls
          div(classes: 'timer-controls d-flex gap-2 mb-4', [
            button(
              type: ButtonType.button,
              classes: 'btn btn-primary',
              disabled: _isRunning,
              onClick: _startTimer,
              [Component.text('Start')],
            ),
            button(
              type: ButtonType.button,
              classes: 'btn btn-secondary',
              disabled: !_isRunning,
              onClick: _pauseTimer,
              [Component.text('Pause')],
            ),
            button(
              type: ButtonType.button,
              classes: 'btn btn-outline-light',
              onClick: _stopTimer,
              [Component.text('Stop')],
            ),
          ]),

          // Duration settings form
          details(
            classes: 'settings w-100',
            [
              summary(classes: 'text-subtle', [Component.text('Mission durations')]),
              form(
                events: {
                  'submit': (event) {
                    event.preventDefault();
                    _saveSettings();
                  },
                },
                classes: 'settings__form row g-2 mt-2 justify-content-center',
                [
                  div(classes: 'col-auto', [
                    label(classes: 'form-label small text-subtle mb-1', [Component.text('Pomodoro (min)')]),
                    input(
                      type: InputType.number,
                      classes: 'form-control form-control-sm',
                      value: '$_inputPomodoro',
                      onInput: (value) {
                        final val = int.tryParse(value?.toString() ?? '');
                        if (val != null) _inputPomodoro = val;
                      },
                    ),
                  ]),
                  div(classes: 'col-auto', [
                    label(classes: 'form-label small text-subtle mb-1', [Component.text('Short Break (min)')]),
                    input(
                      type: InputType.number,
                      classes: 'form-control form-control-sm',
                      value: '$_inputShort',
                      onInput: (value) {
                        final val = int.tryParse(value?.toString() ?? '');
                        if (val != null) _inputShort = val;
                      },
                    ),
                  ]),
                  div(classes: 'col-auto', [
                    label(classes: 'form-label small text-subtle mb-1', [Component.text('Long Break (min)')]),
                    input(
                      type: InputType.number,
                      classes: 'form-control form-control-sm',
                      value: '$_inputLong',
                      onInput: (value) {
                        final val = int.tryParse(value?.toString() ?? '');
                        if (val != null) _inputLong = val;
                      },
                    ),
                  ]),
                  div(classes: 'col-12 mt-3', [
                    button(
                      type: ButtonType.submit,
                      classes: 'btn btn-outline-light btn-sm',
                      [Component.text('Save durations')],
                    ),
                    if (_settingsError.isNotEmpty)
                      p(classes: 'settings__error text-danger small mt-2 mb-0', [
                        Component.text(_settingsError),
                      ]),
                  ]),
                ],
              ),
            ],
          ),
        ],
      ),
    ]);
  }
}
