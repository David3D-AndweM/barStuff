import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order.dart';

class CartItem {
  final Product product;
  int quantity;
  String? notes;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.notes,
  });

  double get totalPrice => product.price * quantity;
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => _items.isEmpty;

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get taxAmount {
    return subtotal * 0.15; // 15% tax
  }

  double get total {
    return subtotal + taxAmount;
  }

  void addItem(Product product, {int quantity = 1, String? notes}) {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
      if (notes != null) {
        _items[existingIndex].notes = notes;
      }
    } else {
      _items.add(CartItem(
        product: product,
        quantity: quantity,
        notes: notes,
      ));
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(productId);
      } else {
        _items[index].quantity = quantity;
        notifyListeners();
      }
    }
  }

  void updateNotes(int productId, String notes) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].notes = notes;
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  Order createOrder({
    required int bartillId,
    required int waiterId,
    required String orderType,
    required String paymentMethod,
    String? location,
    String? section,
  }) {
    final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

    return Order(
      orderNumber: orderNumber,
      bartillId: bartillId,
      waiterId: waiterId,
      orderType: orderType,
      status: 'PENDING',
      subtotal: subtotal,
      taxAmount: taxAmount,
      discountAmount: 0.0,
      totalAmount: total,
      paymentMethod: paymentMethod,
      paymentStatus: 'PENDING',
      location: location,
      section: section,
      items: _items.map((cartItem) => OrderItem(
        productId: cartItem.product.id,
        productName: cartItem.product.name,
        quantity: cartItem.quantity,
        unitPrice: cartItem.product.price,
        totalPrice: cartItem.totalPrice,
        notes: cartItem.notes,
      )).toList(),
    );
  }
}
