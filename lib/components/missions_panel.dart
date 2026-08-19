import 'dart:async';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../bloc/missions/missions_bloc.dart';
import '../bloc/missions/missions_event.dart';
import '../injection.dart';

class MissionsPanel extends StatefulComponent {
  const MissionsPanel({super.key});

  @override
  State<MissionsPanel> createState() => _MissionsPanelState();
}

class _MissionsPanelState extends State<MissionsPanel> {
  late final MissionsBloc _missionsBloc;
  StreamSubscription? _sub;
  String _inputText = '';

  @override
  void initState() {
    super.initState();
    _missionsBloc = getIt<MissionsBloc>();
    _sub = _missionsBloc.stream.listen((_) {
      setState(() {});
    });
    _missionsBloc.add(const LoadMissions());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _addMission() {
    _missionsBloc.add(AddMission(_inputText));
    if (_inputText.trim().isNotEmpty) {
      setState(() {
        _inputText = '';
      });
    }
  }

  @override
  Component build(BuildContext context) {
    final state = _missionsBloc.state;

    return div(classes: 'col-12 col-lg-6', [
      section(
        classes: 'panel card bg-body-tertiary border-0 rounded-4 p-4 p-md-5 h-100',
        attributes: {'aria-labelledby': 'missions-heading'},
        [
          h2(id: 'missions-heading', [Component.text('Missions:')]),
          p(classes: 'missions-tagline text-subtle mb-4', [
            Component.text('Houston, we have tasks…'),
          ]),

          // Input form
          form(
            events: {
              'submit': (event) {
                event.preventDefault();
                _addMission();
              },
            },
            classes: 'mission-form input-group mb-1',
            [
              input(
                type: InputType.text,
                classes: 'form-control',
                id: 'mission-input',
                value: _inputText,
                onInput: (value) {
                  _inputText = value?.toString() ?? '';
                },
                attributes: {
                  'placeholder': 'Add your mission!..',
                  'autocomplete': 'off',
                },
              ),
              button(
                type: ButtonType.submit,
                classes: 'btn btn-primary',
                attributes: {'aria-label': 'Add mission'},
                [
                  span(attributes: {'aria-hidden': 'true'}, [Component.text('+')]),
                ],
              ),
            ],
          ),

          if (state.errorText.isNotEmpty)
            p(classes: 'mission-form__error text-danger small', [
              Component.text(state.errorText),
            ]),

          // Mission list
          ul(id: 'mission-list', classes: 'mission-list list-group list-group-flush mt-3', [
            for (final mission in state.missions)
              li(
                classes: 'mission-item list-group-item d-flex align-items-center gap-2 '
                    '${mission.completed ? 'is-complete' : ''} '
                    '${mission.isCurrent ? 'is-current' : ''}',
                [
                  input(
                    type: InputType.checkbox,
                    classes: 'mission-item__checkbox form-check-input mt-0',
                    id: 'mission-check-${mission.id}',
                    checked: mission.completed,
                    onChange: (value) {
                      _missionsBloc.add(ToggleMissionComplete(mission.id));
                    },
                  ),
                  label(
                    classes: 'mission-item__label',
                    htmlFor: 'mission-check-${mission.id}',
                    [Component.text(mission.text)],
                  ),
                  button(
                    type: ButtonType.button,
                    classes: 'mission-item__current-btn btn btn-sm btn-outline-secondary rounded-pill',
                    attributes: {'aria-pressed': mission.isCurrent ? 'true' : 'false'},
                    onClick: () => _missionsBloc.add(SetCurrentMission(mission.id)),
                    [Component.text(mission.isCurrent ? 'Current' : 'Set current')],
                  ),
                  button(
                    type: ButtonType.button,
                    classes: 'mission-item__delete btn-close btn-close-white',
                    attributes: {'aria-label': 'Delete mission "${mission.text}"'},
                    onClick: () => _missionsBloc.add(DeleteMission(mission.id)),
                    [],
                  ),
                ],
              ),
          ]),
        ],
      ),
    ]);
  }
}
