class Receipt {
  final int? id;
  final int orderId;
  final String receiptNumber;
  final DateTime issuedAt;
  final double totalAmount;
  final double taxAmount;
  final String paymentMethod;
  final String? customerName;
  final String? customerEmail;
  final String? customerPhone;
  final String? notes;

  Receipt({
    this.id,
    required this.orderId,
    required this.receiptNumber,
    required this.issuedAt,
    required this.totalAmount,
    required this.taxAmount,
    required this.paymentMethod,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.notes,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'],
      orderId: json['order'],
      receiptNumber: json['receipt_number'],
      issuedAt: DateTime.parse(json['issued_at']),
      totalAmount: double.parse(json['total_amount'].toString()),
      taxAmount: double.parse(json['tax_amount'].toString()),
      paymentMethod: json['payment_method'],
      customerName: json['customer_name'],
      customerEmail: json['customer_email'],
      customerPhone: json['customer_phone'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'order': orderId,
      'receipt_number': receiptNumber,
      'issued_at': issuedAt.toIso8601String(),
      'total_amount': totalAmount.toString(),
      'tax_amount': taxAmount.toString(),
      'payment_method': paymentMethod,
      if (customerName != null) 'customer_name': customerName,
      if (customerEmail != null) 'customer_email': customerEmail,
      if (customerPhone != null) 'customer_phone': customerPhone,
      if (notes != null) 'notes': notes,
    };
  }
}
