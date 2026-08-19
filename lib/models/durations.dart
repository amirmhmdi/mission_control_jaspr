class DurationsSettings {
  final int pomodoro;
  final int shortBreak;
  final int longBreak;

  const DurationsSettings({
    this.pomodoro = 25,
    this.shortBreak = 5,
    this.longBreak = 15,
  });

  factory DurationsSettings.fromJson(Map<String, dynamic> json) {
    return DurationsSettings(
      pomodoro: (json['pomodoro'] as num?)?.toInt() ?? 25,
      shortBreak: (json['short'] as num?)?.toInt() ?? 5,
      longBreak: (json['long'] as num?)?.toInt() ?? 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pomodoro': pomodoro,
      'short': shortBreak,
      'long': longBreak,
    };
  }

  DurationsSettings copyWith({
    int? pomodoro,
    int? shortBreak,
    int? longBreak,
  }) {
    return DurationsSettings(
      pomodoro: pomodoro ?? this.pomodoro,
      shortBreak: shortBreak ?? this.shortBreak,
      longBreak: longBreak ?? this.longBreak,
    );
  }
}
