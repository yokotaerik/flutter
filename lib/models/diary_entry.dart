class DiaryEntry {
  String title;
  String content;
  DateTime date;

  DiaryEntry({required this.title, required this.content, required this.date});

  Map<String, dynamic> toJson() => {
        'title': title,
        'content': content,
        'date': date.toIso8601String(),
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
        title: json['title'],
        content: json['content'],
        date: DateTime.parse(json['date']),
      );
}
