class MenuItem {
  final String id;
  final String name;
  final double price;
  final String category;
  final String imageUrl;
  final String station;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.station,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      category: json['category'],
      imageUrl: json['image_url'],
      station: json['station'],
    );
  }
}

class CartItem {
  final String id; // Unique ID for each cart entry
  final String menuItemId;
  final String itemName;
  final int quantity;
  final String notes;
  final double price;
  final String station;

  CartItem({
    required this.id,
    required this.menuItemId,
    required this.itemName,
    required this.quantity,
    required this.notes,
    required this.price,
    required this.station,
  });

  double get totalPrice => price * quantity;

  CartItem copyWith({int? quantity, String? notes}) {
    return CartItem(
      id: id,
      menuItemId: menuItemId,
      itemName: itemName,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      price: price,
      station: station,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_name': itemName,
      'quantity': quantity,
      'notes': notes,
      'price': price,
      'station': station,
    };
  }
}
