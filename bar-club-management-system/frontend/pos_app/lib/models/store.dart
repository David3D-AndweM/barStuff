class Store {
  final int? id;
  final String name;
  final String? address;
  final String? phone;
  final bool isActive;

  Store({
    this.id,
    required this.name,
    this.address,
    this.phone,
    this.isActive = true,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      phone: json['phone'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      'is_active': isActive,
    };
  }
}

class BarTill {
  final int? id;
  final String name;
  final int storeId;
  final String? storeName;
  final String type;
  final bool isActive;
  final double? currentBalance;

  BarTill({
    this.id,
    required this.name,
    required this.storeId,
    this.storeName,
    this.type = 'TILL',
    this.isActive = true,
    this.currentBalance,
  });

  factory BarTill.fromJson(Map<String, dynamic> json) {
    return BarTill(
      id: json['id'],
      name: json['name'],
      storeId: json['store'],
      storeName: json['store_name'],
      type: json['type'] ?? 'TILL',
      isActive: json['is_active'] ?? true,
      currentBalance: json['current_balance'] != null
          ? double.parse(json['current_balance'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'store': storeId,
      'type': type,
      'is_active': isActive,
      if (currentBalance != null) 'current_balance': currentBalance.toString(),
    };
  }
}
