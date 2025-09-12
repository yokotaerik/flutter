class Project {
  final int? id;
  final String name;
  final String description;
  final String status;

  Project({this.id, required this.name, required this.description, required this.status});

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'status': status,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

