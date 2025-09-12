class Movie {
  final int? id;
  final String title;
  final String director;
  final int year;

  Movie({this.id, required this.title, required this.director, required this.year});

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int?,
      title: map['title'] as String,
      director: map['director'] as String,
      year: map['year'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'director': director,
      'year': year,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
