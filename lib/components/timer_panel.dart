import 'dart:async';
import 'dart:math' as math;
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../bloc/timer/timer_bloc.dart';
import '../bloc/timer/timer_event.dart';
import '../injection.dart';

class TimerPanel extends StatefulComponent {
  const TimerPanel({super.key});

  @override
  State<TimerPanel> createState() => _TimerPanelState();
}

class _TimerPanelState extends State<TimerPanel> {
  static const double ringRadius = 98.0;
  static final double ringCircumference = 2 * math.pi * ringRadius;

  late final TimerBloc _timerBloc;
  StreamSubscription? _sub;

  late int _inputPomodoro;
  late int _inputShort;
  late int _inputLong;

  @override
  void initState() {
    super.initState();
    _timerBloc = getIt<TimerBloc>();
    _sub = _timerBloc.stream.listen((_) {
      setState(() {});
    });
    _timerBloc.add(const LoadTimerSettings());

    final d = _timerBloc.state.durations;
    _inputPomodoro = d.pomodoro;
    _inputShort = d.shortBreak;
    _inputLong = d.longBreak;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSecs) {
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Component build(BuildContext context) {
    final state = _timerBloc.state;
    final totalSecs = state.totalSecondsForCurrentMode;
    final progressFraction = totalSecs > 0 ? state.remainingSeconds / totalSecs : 0.0;
    final strokeDashoffset = ringCircumference * (1.0 - progressFraction);

    String sessionLabel = '';
    if (state.mode == 'pomodoro') {
      final cycleInBlock = (state.completedPomodoros % 4) + 1;
      sessionLabel = 'Mission $cycleInBlock of 4';
    } else if (state.mode == 'short') {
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
              classes: 'nav-link mode-tab ${state.mode == 'pomodoro' ? 'is-active' : ''}',
              onClick: () => _timerBloc.add(const SetTimerMode('pomodoro')),
              [Component.text('Pomodoro')],
            ),
            button(
              type: ButtonType.button,
              classes: 'nav-link mode-tab ${state.mode == 'short' ? 'is-active' : ''}',
              onClick: () => _timerBloc.add(const SetTimerMode('short')),
              [Component.text('Short Break')],
            ),
            button(
              type: ButtonType.button,
              classes: 'nav-link mode-tab ${state.mode == 'long' ? 'is-active' : ''}',
              onClick: () => _timerBloc.add(const SetTimerMode('long')),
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
              Component.text(_formatTime(state.remainingSeconds)),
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
              disabled: state.isRunning,
              onClick: () => _timerBloc.add(const StartTimer()),
              [Component.text('Start')],
            ),
            button(
              type: ButtonType.button,
              classes: 'btn btn-secondary',
              disabled: !state.isRunning,
              onClick: () => _timerBloc.add(const PauseTimer()),
              [Component.text('Pause')],
            ),
            button(
              type: ButtonType.button,
              classes: 'btn btn-outline-light',
              onClick: () => _timerBloc.add(const StopTimer()),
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
                    _timerBloc.add(SaveTimerDurations(
                      pomodoro: _inputPomodoro,
                      shortBreak: _inputShort,
                      longBreak: _inputLong,
                    ));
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
                    if (state.settingsError.isNotEmpty)
                      p(classes: 'settings__error text-danger small mt-2 mb-0', [
                        Component.text(state.settingsError),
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
