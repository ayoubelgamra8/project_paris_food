import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartItem {
  final String id;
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
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};
  int? _selectedTable;
  String _orderType = 'dining'; // 'dining', 'takeaway', 'delivery'
  int _navigationIndex = 0;

  Map<String, CartItem> get items => {..._items};

  int? get selectedTable => _selectedTable;
  String get orderType => _orderType;
  int get navigationIndex => _navigationIndex;

  void setNavigationIndex(int index) {
    _navigationIndex = index;
    notifyListeners();
  }

  int get itemCount => _items.length;

  int get totalQuantity {
    var count = 0;
    _items.forEach((key, item) {
      count += item.quantity;
    });
    return count;
  }

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  void setTable(int? tableNumber) {
    _selectedTable = tableNumber;
    if (tableNumber != null && tableNumber > 0) {
      _orderType = 'dining';
    }
    notifyListeners();
  }

  void setOrderType(String type) {
    _orderType = type;
    if (type != 'dining') {
      _selectedTable = 0;
    }
    notifyListeners();
  }

  void addItem(MenuItem menuItem, int quantity, String notes) {
    // Logic to check if item already exists and increment quantity instead of adding new
    bool found = false;
    String? existingId;
    _items.forEach((id, item) {
      if (item.menuItemId == menuItem.id && item.notes == notes) {
        found = true;
        existingId = id;
      }
    });

    if (found && existingId != null) {
      _items[existingId!] = _items[existingId!]!.copyWith(
        quantity: _items[existingId!]!.quantity + quantity,
      );
    } else {
      final id = const Uuid().v4();
      _items[id] = CartItem(
        id: id,
        menuItemId: menuItem.id,
        itemName: menuItem.name,
        quantity: quantity,
        notes: notes,
        price: menuItem.price,
        station: menuItem.station,
      );
    }
    notifyListeners();
  }

  void updateQuantity(String id, int delta) {
    if (_items.containsKey(id)) {
      final currentQty = _items[id]!.quantity;
      final newQty = currentQty + delta;

      if (newQty <= 0) {
        _items.remove(id);
      } else {
        _items[id] = _items[id]!.copyWith(quantity: newQty);
      }
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _selectedTable = null;
    _orderType = 'dining';
    notifyListeners();
  }

  Future<void> sendOrderToSupabase() async {
    if (_items.isEmpty) return;

    final supabase = Supabase.instance.client;

    try {
      // 1. Insert into orders table
      final orderResponse = await supabase
          .from('orders')
          .insert({
            'table_number': (_selectedTable ?? 1).toString(),
            'order_total': totalAmount,
            'status': 'pending',
            'order_type': _orderType,
          })
          .select()
          .single();

      final orderId = orderResponse['id'];

      // 2. Insert items into order_items table
      final List<Map<String, dynamic>> itemsToInsert = _items.values.map((
        item,
      ) {
        return {
          'order_id': orderId,
          'item_name': item.itemName,
          'quantity': item.quantity,
          'notes': item.notes,
        };
      }).toList();

      await supabase.from('order_items').insert(itemsToInsert);

      // 3. Clear cart
      clear();
    } catch (e) {
      debugPrint('Error sending order: $e');
      rethrow;
    }
  }
}
