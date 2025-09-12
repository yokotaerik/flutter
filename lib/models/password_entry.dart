class PasswordEntry {
  int? id;
  String service;
  String username;
  String password;

  PasswordEntry({this.id, required this.service, required this.username, required this.password});

  Map<String, dynamic> toMap() => {
        'id': id,
        'service': service,
        'username': username,
        'password': password,
      };

  factory PasswordEntry.fromMap(Map<String, dynamic> map) => PasswordEntry(
        id: map['id'],
        service: map['service'],
        username: map['username'],
        password: map['password'],
      );
}
