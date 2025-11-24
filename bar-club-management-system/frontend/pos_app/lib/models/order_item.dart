class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final String? productName;
  final int quantity;
  final double unitPrice;
  final double subtotal;
  final double discount;
  final double taxAmount;
  final double totalPrice;
  final String? specialInstructions;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.discount = 0.0,
    this.taxAmount = 0.0,
    required this.totalPrice,
    this.specialInstructions,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order'],
      productId: json['product'],
      productName: json['product_name'],
      quantity: json['quantity'],
      unitPrice: double.parse(json['unit_price'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
      discount: json['discount'] != null ? double.parse(json['discount'].toString()) : 0.0,
      taxAmount: json['tax_amount'] != null ? double.parse(json['tax_amount'].toString()) : 0.0,
      totalPrice: double.parse(json['total_price'].toString()),
      specialInstructions: json['special_instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'order': orderId,
      'product': productId,
      'quantity': quantity,
      'unit_price': unitPrice.toString(),
      'subtotal': subtotal.toString(),
      'discount': discount.toString(),
      'tax_amount': taxAmount.toString(),
      'total_price': totalPrice.toString(),
      if (specialInstructions != null) 'special_instructions': specialInstructions,
    };
  }
}
