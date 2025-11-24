class Inventory {
  final int id;
  final int productId;
  final String? productName;
  final int storeId;
  final String? storeName;
  final int? barTillId;
  final String? barTillName;
  final double currentStock;
  final double minimumStock;
  final double maximumStock;
  final String? location;
  final bool isLowStock;
  final DateTime? lastRestocked;

  Inventory({
    required this.id,
    required this.productId,
    this.productName,
    required this.storeId,
    this.storeName,
    this.barTillId,
    this.barTillName,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    this.location,
    required this.isLowStock,
    this.lastRestocked,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      id: json['id'],
      productId: json['product'],
      productName: json['product_name'],
      storeId: json['store'],
      storeName: json['store_name'],
      barTillId: json['bar_till'],
      barTillName: json['bar_till_name'],
      currentStock: double.parse(json['current_stock'].toString()),
      minimumStock: double.parse(json['minimum_stock'].toString()),
      maximumStock: double.parse(json['maximum_stock'].toString()),
      location: json['location'],
      isLowStock: json['is_low_stock'] ?? false,
      lastRestocked: json['last_restocked'] != null
          ? DateTime.parse(json['last_restocked'])
          : null,
    );
  }
}

// Alias for easier usage in storeman screens
class InventoryItem {
  final int? id;
  final int productId;
  final double quantity;
  final double reorderLevel;
  final String unit;

  InventoryItem({
    this.id,
    required this.productId,
    required this.quantity,
    required this.reorderLevel,
    required this.unit,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      productId: json['product'],
      quantity: double.parse(json['current_stock'].toString()),
      reorderLevel: double.parse(json['minimum_stock'].toString()),
      unit: json['unit'] ?? 'units',
    );
  }
}

class SupplierOrder {
  final int? id;
  final int supplierId;
  final String orderDate;
  final String expectedDelivery;
  final String? receivedDate;
  final String status;
  final double totalAmount;
  final String notes;

  SupplierOrder({
    this.id,
    required this.supplierId,
    required this.orderDate,
    required this.expectedDelivery,
    this.receivedDate,
    required this.status,
    required this.totalAmount,
    required this.notes,
  });

  factory SupplierOrder.fromJson(Map<String, dynamic> json) {
    return SupplierOrder(
      id: json['id'],
      supplierId: json['supplier'] ?? 1,
      orderDate: json['order_date'] ?? DateTime.now().toIso8601String(),
      expectedDelivery: json['expected_delivery'] ?? DateTime.now().toIso8601String(),
      receivedDate: json['received_date'],
      status: json['status'] ?? 'pending',
      totalAmount: json['total_amount'] != null
          ? double.parse(json['total_amount'].toString())
          : 0.0,
      notes: json['notes'] ?? '',
    );
  }
}

class StockMovement {
  final int id;
  final int inventoryId;
  final String? productName;
  final String movementType;
  final double quantity;
  final String? reason;
  final int? performedById;
  final String? performedByName;
  final DateTime createdAt;

  StockMovement({
    required this.id,
    required this.inventoryId,
    this.productName,
    required this.movementType,
    required this.quantity,
    this.reason,
    this.performedById,
    this.performedByName,
    required this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'],
      inventoryId: json['inventory'],
      productName: json['product_name'],
      movementType: json['movement_type'],
      quantity: double.parse(json['quantity'].toString()),
      reason: json['reason'],
      performedById: json['performed_by'],
      performedByName: json['performed_by_name'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inventory': inventoryId,
      'movement_type': movementType,
      'quantity': quantity.toString(),
      'reason': reason,
    };
  }
}

class StockRequest {
  final int? id;
  final int? requestedById;
  final String? requestedByName;
  final int fromStoreId;
  final String? fromStoreName;
  final int toStoreId;
  final String? toStoreName;
  final int productId;
  final String? productName;
  final double requestedQuantity;
  final double? approvedQuantity;
  final String status;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StockRequest({
    this.id,
    this.requestedById,
    this.requestedByName,
    required this.fromStoreId,
    this.fromStoreName,
    required this.toStoreId,
    this.toStoreName,
    required this.productId,
    this.productName,
    required this.requestedQuantity,
    this.approvedQuantity,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory StockRequest.fromJson(Map<String, dynamic> json) {
    return StockRequest(
      id: json['id'],
      requestedById: json['requested_by'],
      requestedByName: json['requested_by_name'],
      fromStoreId: json['from_store'],
      fromStoreName: json['from_store_name'],
      toStoreId: json['to_store'],
      toStoreName: json['to_store_name'],
      productId: json['product'],
      productName: json['product_name'],
      requestedQuantity: double.parse(json['requested_quantity'].toString()),
      approvedQuantity: json['approved_quantity'] != null
          ? double.parse(json['approved_quantity'].toString())
          : null,
      status: json['status'],
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'from_store': fromStoreId,
      'to_store': toStoreId,
      'product': productId,
      'requested_quantity': requestedQuantity.toString(),
      'notes': notes,
    };
  }
}
