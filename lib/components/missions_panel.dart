import 'dart:async';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../models/mission.dart';
import '../services/storage_service.dart';

class MissionsPanel extends StatefulComponent {
  final void Function(int doneCount, int incompleteCount) onMissionsChanged;

  const MissionsPanel({
    super.key,
    required this.onMissionsChanged,
  });

  @override
  State<MissionsPanel> createState() => _MissionsPanelState();
}

class _MissionsPanelState extends State<MissionsPanel> {
  List<Mission> _missions = [];
  String _inputText = '';
  String _errorText = '';

  @override
  void initState() {
    super.initState();
    _loadMissions();
  }

  void _loadMissions() {
    final raw = StorageService.loadJSON('missions', []);
    if (raw is List) {
      _missions = raw
          .whereType<Map<String, dynamic>>()
          .map((item) => Mission.fromJson(item))
          .toList();
    } else {
      _missions = [];
    }
    _notifyParent();
  }

  void _persist() {
    StorageService.saveJSON('missions', _missions.map((m) => m.toJson()).toList());
    _notifyParent();
  }

  void _notifyParent() {
    final done = _missions.where((m) => m.completed).length;
    final incomplete = _missions.where((m) => !m.completed).length;
    Future.microtask(() {
      component.onMissionsChanged(done, incomplete);
    });
  }

  void _addMission() {
    final trimmed = _inputText.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _errorText = 'Enter a mission before adding it.';
      });
      return;
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newMission = Mission(id: id, text: trimmed);

    setState(() {
      _missions.add(newMission);
      _inputText = '';
      _errorText = '';
    });
    _persist();
  }

  void _toggleComplete(String id) {
    setState(() {
      _missions = _missions.map((m) {
        if (m.id == id) {
          return m.copyWith(completed: !m.completed);
        }
        return m;
      }).toList();
    });
    _persist();
  }

  void _setCurrent(String id) {
    setState(() {
      _missions = _missions.map((m) {
        if (m.id == id) {
          return m.copyWith(isCurrent: !m.isCurrent);
        } else {
          return m.copyWith(isCurrent: false);
        }
      }).toList();
    });
    _persist();
  }

  void _removeMission(String id) {
    setState(() {
      _missions.removeWhere((m) => m.id == id);
    });
    _persist();
  }

  @override
  Component build(BuildContext context) {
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

          if (_errorText.isNotEmpty)
            p(classes: 'mission-form__error text-danger small', [
              Component.text(_errorText),
            ]),

          // Mission list
          ul(id: 'mission-list', classes: 'mission-list list-group list-group-flush mt-3', [
            for (final mission in _missions)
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
                      _toggleComplete(mission.id);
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
                    onClick: () => _setCurrent(mission.id),
                    [Component.text(mission.isCurrent ? 'Current' : 'Set current')],
                  ),
                  button(
                    type: ButtonType.button,
                    classes: 'mission-item__delete btn-close btn-close-white',
                    attributes: {'aria-label': 'Delete mission "${mission.text}"'},
                    onClick: () => _removeMission(mission.id),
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
