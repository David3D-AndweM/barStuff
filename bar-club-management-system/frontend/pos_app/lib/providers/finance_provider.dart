import 'package:flutter/foundation.dart';
import '../models/finance.dart';
import '../services/api/finance_service.dart';

class FinanceProvider with ChangeNotifier {
  final FinanceService _service = FinanceService();

  List<CashUp> _cashUps = [];
  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _error;

  List<CashUp> get cashUps => _cashUps;
  List<Expense> get expenses => _expenses;
  List<Expense> get pendingExpenses =>
      _expenses.where((e) => e.status == 'PENDING').toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCashUps() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getCashUps();
      _cashUps = ((result['results'] ?? []) as List)
          .map((json) => CashUp.fromJson(json as Map<String, dynamic>))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCashUp(CashUp cashUp) async {
    try {
      await _service.createCashUp(cashUp.toJson());
      await loadCashUps();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadExpenses({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _service.getExpenses(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createExpense(Expense expense) async {
    try {
      await _service.createExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveExpense(int id) async {
    try {
      await _service.updateExpenseStatus(id, 'APPROVED');
      await loadExpenses();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
