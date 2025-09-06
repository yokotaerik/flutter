class ShoppingItem {
  String name;
  bool check;

  ShoppingItem({required this.name, required this.check});

  Map<String, dynamic> toJson() => {'name': name, 'check': check};

  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      ShoppingItem(name: json["name"], check: json['check']);
}
