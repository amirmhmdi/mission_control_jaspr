import 'package:bloc/bloc.dart';

import '../../models/mission.dart';
import '../../services/storage_service.dart';
import 'missions_event.dart';
import 'missions_state.dart';

class MissionsBloc extends Bloc<MissionsEvent, MissionsState> {
  final StorageService storageService;

  MissionsBloc({required this.storageService}) : super(const MissionsState()) {
    on<LoadMissions>(_onLoadMissions);
    on<AddMission>(_onAddMission);
    on<ToggleMissionComplete>(_onToggleMissionComplete);
    on<SetCurrentMission>(_onSetCurrentMission);
    on<DeleteMission>(_onDeleteMission);
  }

  void _onLoadMissions(LoadMissions event, Emitter<MissionsState> emit) {
    final raw = storageService.loadJSON('missions', []);
    List<Mission> loaded = [];
    if (raw is List) {
      loaded = raw
          .whereType<Map<String, dynamic>>()
          .map((item) => Mission.fromJson(item))
          .toList();
    }
    emit(state.copyWith(missions: loaded, errorText: ''));
  }

  void _onAddMission(AddMission event, Emitter<MissionsState> emit) {
    final trimmed = event.text.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(errorText: 'Enter a mission before adding it.'));
      return;
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newMission = Mission(id: id, text: trimmed);
    final updated = List<Mission>.from(state.missions)..add(newMission);

    storageService.saveJSON('missions', updated.map((m) => m.toJson()).toList());
    emit(state.copyWith(missions: updated, errorText: ''));
  }

  void _onToggleMissionComplete(
      ToggleMissionComplete event, Emitter<MissionsState> emit) {
    final updated = state.missions.map((m) {
      if (m.id == event.id) {
        return m.copyWith(completed: !m.completed);
      }
      return m;
    }).toList();

    storageService.saveJSON('missions', updated.map((m) => m.toJson()).toList());
    emit(state.copyWith(missions: updated));
  }

  void _onSetCurrentMission(
      SetCurrentMission event, Emitter<MissionsState> emit) {
    final updated = state.missions.map((m) {
      if (m.id == event.id) {
        return m.copyWith(isCurrent: !m.isCurrent);
      } else {
        return m.copyWith(isCurrent: false);
      }
    }).toList();

    storageService.saveJSON('missions', updated.map((m) => m.toJson()).toList());
    emit(state.copyWith(missions: updated));
  }

  void _onDeleteMission(DeleteMission event, Emitter<MissionsState> emit) {
    final updated = state.missions.where((m) => m.id != event.id).toList();

    storageService.saveJSON('missions', updated.map((m) => m.toJson()).toList());
    emit(state.copyWith(missions: updated));
  }
}
