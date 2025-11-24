class CashUp {
  final int? id;
  final int barTillId;
  final String? bartillName;
  final int performedById;
  final String? performedByName;
  final DateTime shiftStart;
  final DateTime shiftEnd;
  final double openingBalance;
  final double closingBalance;
  final double expectedAmount;
  final double actualAmount;
  final double cardSales;
  final double mobileSales;
  final double totalSales;
  final double variance;
  final String status;
  final String? notes;
  final DateTime? createdAt;

  CashUp({
    this.id,
    required this.barTillId,
    this.bartillName,
    required this.performedById,
    this.performedByName,
    required this.shiftStart,
    required this.shiftEnd,
    required this.openingBalance,
    required this.closingBalance,
    required this.expectedAmount,
    required this.actualAmount,
    required this.cardSales,
    required this.mobileSales,
    required this.totalSales,
    required this.variance,
    this.status = 'pending',
    this.notes,
    this.createdAt,
  });

  factory CashUp.fromJson(Map<String, dynamic> json) {
    return CashUp(
      id: json['id'],
      barTillId: json['bartill'],
      bartillName: json['bartill_name'],
      performedById: json['performed_by'],
      performedByName: json['performed_by_name'],
      shiftStart: DateTime.parse(json['shift_start']),
      shiftEnd: DateTime.parse(json['shift_end']),
      openingBalance: double.parse(json['opening_balance'].toString()),
      closingBalance: double.parse(json['closing_balance'].toString()),
      expectedAmount: double.parse(json['expected_cash'].toString()),
      actualAmount: double.parse(json['actual_cash'].toString()),
      cardSales: double.parse(json['card_sales'].toString()),
      mobileSales: double.parse(json['mobile_sales'].toString()),
      totalSales: double.parse(json['total_sales'].toString()),
      variance: double.parse(json['total_variance'].toString()),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bartill': barTillId,
      'shift_start': shiftStart.toIso8601String(),
      'shift_end': shiftEnd.toIso8601String(),
      'opening_balance': openingBalance.toString(),
      'closing_balance': closingBalance.toString(),
      'expected_cash': expectedAmount.toString(),
      'actual_cash': actualAmount.toString(),
      'card_sales': cardSales.toString(),
      'mobile_sales': mobileSales.toString(),
      'total_sales': totalSales.toString(),
      'status': status,
      'notes': notes,
    };
  }
}

class TillSession {
  final int? id;
  final int cashierId;
  final int barTillId;
  final String startTime;
  final String? endTime;
  final double openingBalance;
  final double? closingBalance;
  final String status;

  TillSession({
    this.id,
    required this.cashierId,
    required this.barTillId,
    required this.startTime,
    this.endTime,
    required this.openingBalance,
    this.closingBalance,
    required this.status,
  });

  factory TillSession.fromJson(Map<String, dynamic> json) {
    return TillSession(
      id: json['id'],
      cashierId: json['cashier'],
      barTillId: json['bar_till'],
      startTime: json['start_time'] ?? DateTime.now().toIso8601String(),
      endTime: json['end_time'],
      openingBalance: json['opening_balance'] != null
          ? double.parse(json['opening_balance'].toString())
          : 0.0,
      closingBalance: json['closing_balance'] != null
          ? double.parse(json['closing_balance'].toString())
          : null,
      status: json['status'] ?? 'active',
    );
  }
}

class Expense {
  final int? id;
  final int storeId;
  final String? storeName;
  final String category;
  final double amount;
  final String description;
  final int? approvedById;
  final String? approvedByName;
  final String status;
  final String? receiptUrl;
  final DateTime? expenseDate;
  final DateTime? createdAt;

  Expense({
    this.id,
    required this.storeId,
    this.storeName,
    required this.category,
    required this.amount,
    required this.description,
    this.approvedById,
    this.approvedByName,
    required this.status,
    this.receiptUrl,
    this.expenseDate,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      storeId: json['store'],
      storeName: json['store_name'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      description: json['description'],
      approvedById: json['approved_by'],
      approvedByName: json['approved_by_name'],
      status: json['status'],
      receiptUrl: json['receipt'],
      expenseDate: json['expense_date'] != null
          ? DateTime.parse(json['expense_date'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store': storeId,
      'category': category,
      'amount': amount.toString(),
      'description': description,
      'expense_date': expenseDate?.toIso8601String(),
    };
  }
}
