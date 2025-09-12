class InventoryItem {
  final int? id;
  final String name;
  final int quantity;
  final double price;

  InventoryItem({this.id, required this.name, required this.quantity, required this.price});

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'quantity': quantity,
      'price': price,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
