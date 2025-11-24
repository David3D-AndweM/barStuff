class Order {
  final int? id;
  final String orderNumber;
  final int bartillId;
  final String? bartillName;
  final int? waiterId;
  final String? waiterName;
  final String orderType;
  final String status;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final String paymentMethod;
  final String? paymentStatus;
  final String? location;
  final String? section;
  final List<OrderItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Order({
    this.id,
    required this.orderNumber,
    required this.bartillId,
    this.bartillName,
    this.waiterId,
    this.waiterName,
    required this.orderType,
    required this.status,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.totalAmount,
    required this.paymentMethod,
    this.paymentStatus,
    this.location,
    this.section,
    required this.items,
    this.createdAt,
    this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['order_number'],
      bartillId: json['bartill'],
      bartillName: json['bartill_name'],
      waiterId: json['waiter'],
      waiterName: json['waiter_name'],
      orderType: json['order_type'],
      status: json['status'],
      subtotal: double.parse(json['subtotal'].toString()),
      taxAmount: double.parse(json['tax_amount'].toString()),
      discountAmount: double.parse(json['discount_amount'].toString()),
      totalAmount: double.parse(json['total_amount'].toString()),
      paymentMethod: json['payment_method'],
      paymentStatus: json['payment_status'],
      location: json['location'],
      section: json['section'],
      items: json['items'] != null
          ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList()
          : [],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_number': orderNumber,
      'bartill': bartillId,
      'waiter': waiterId,
      'order_type': orderType,
      'status': status,
      'subtotal': subtotal.toString(),
      'tax_amount': taxAmount.toString(),
      'discount_amount': discountAmount.toString(),
      'total_amount': totalAmount.toString(),
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'location': location,
      'section': section,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }

  // Helper getter for display
  String get seatingInfo {
    if (location != null && section != null) {
      return '$location - $section';
    } else if (location != null) {
      return location!;
    } else if (section != null) {
      return section!;
    }
    return 'No seating';
  }
}

class OrderItem {
  final int? id;
  final int productId;
  final String? productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;

  OrderItem({
    this.id,
    required this.productId,
    this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      productId: json['product'],
      productName: json['product_name'],
      quantity: json['quantity'],
      unitPrice: double.parse(json['unit_price'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'quantity': quantity,
      'unit_price': unitPrice.toString(),
      'total_price': totalPrice.toString(),
      'notes': notes,
    };
  }
}
