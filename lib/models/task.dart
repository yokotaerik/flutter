class Task {
  final int? id;
  final String title;
  final String priority; // 'Alta', 'Média', 'Baixa'

  Task({this.id, required this.title, required this.priority});

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      priority: map['priority'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'priority': priority,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
