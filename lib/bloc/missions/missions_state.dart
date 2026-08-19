import '../../models/mission.dart';

class MissionsState {
  final List<Mission> missions;
  final String errorText;

  const MissionsState({
    this.missions = const [],
    this.errorText = '',
  });

  int get doneCount => missions.where((m) => m.completed).length;
  int get incompleteCount => missions.where((m) => !m.completed).length;

  MissionsState copyWith({
    List<Mission>? missions,
    String? errorText,
  }) {
    return MissionsState(
      missions: missions ?? this.missions,
      errorText: errorText ?? this.errorText,
    );
  }
}
