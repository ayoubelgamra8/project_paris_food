class Order {
  final String id;
  final int tableNumber;
  final String waiterName;
  final String status;
  final double totalPrice;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.tableNumber,
    required this.waiterName,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      tableNumber: json['table_number'],
      waiterName: json['waiter_name'],
      status: json['status'],
      totalPrice: json['total_price'].toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      items: (json['order_items'] as List? ?? [])
          .map((i) => OrderItem.fromJson(i))
          .toList(),
    );
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String itemName;
  final int quantity;
  final String notes;
  final String station;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.itemName,
    required this.quantity,
    required this.notes,
    required this.station,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      itemName: json['item_name'],
      quantity: json['quantity'],
      notes: json['notes'] ?? '',
      station: json['station'],
    );
  }
}
