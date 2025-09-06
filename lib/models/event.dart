class Event {
  DateTime dateTime;
  String description;

  Event({required this.dateTime, required this.description});

  Map<String, dynamic> toJson() => {
        'dateTime': dateTime.toIso8601String(),
        'description': description,
      };

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        dateTime: DateTime.parse(json['dateTime']),
        description: json['description'],
      );
}
