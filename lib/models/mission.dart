class Mission {
  final String id;
  final String text;
  final bool completed;
  final bool isCurrent;

  const Mission({
    required this.id,
    required this.text,
    this.completed = false,
    this.isCurrent = false,
  });

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'completed': completed,
      'isCurrent': isCurrent,
    };
  }

  Mission copyWith({
    String? id,
    String? text,
    bool? completed,
    bool? isCurrent,
  }) {
    return Mission(
      id: id ?? this.id,
      text: text ?? this.text,
      completed: completed ?? this.completed,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }
}
