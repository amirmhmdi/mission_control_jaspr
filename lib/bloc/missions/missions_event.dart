abstract class MissionsEvent {
  const MissionsEvent();
}

class LoadMissions extends MissionsEvent {
  const LoadMissions();
}

class AddMission extends MissionsEvent {
  final String text;
  const AddMission(this.text);
}

class ToggleMissionComplete extends MissionsEvent {
  final String id;
  const ToggleMissionComplete(this.id);
}

class SetCurrentMission extends MissionsEvent {
  final String id;
  const SetCurrentMission(this.id);
}

class DeleteMission extends MissionsEvent {
  final String id;
  const DeleteMission(this.id);
}
