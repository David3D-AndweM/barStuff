import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/store.dart';
import '../services/api/auth_service.dart';
import '../services/api/store_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final StoreService _storeService = StoreService();

  User? _user;
  BarTill? _selectedBarTill;
  List<BarTill> _availableBarTills = [];
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  BarTill? get selectedBarTill => _selectedBarTill;
  List<BarTill> get availableBarTills => _availableBarTills;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.login(username, password);

      if (result['success']) {
        _user = result['user'];
        await _loadUserBarTills();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An error occurred during login';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadUserBarTills() async {
    try {
      final result = await _storeService.getBarTills();
      _availableBarTills = ((result['results'] ?? []) as List)
          .map((json) => BarTill.fromJson(json as Map<String, dynamic>))
          .toList();

      // Load previously selected bar/till
      final prefs = await SharedPreferences.getInstance();
      final savedBarTillId = prefs.getInt('selected_bar_till_id');

      if (savedBarTillId != null) {
        _selectedBarTill = _availableBarTills.firstWhere(
          (bt) => bt.id == savedBarTillId,
          orElse: () => _availableBarTills.isNotEmpty ? _availableBarTills.first : null as BarTill,
        );
      } else if (_availableBarTills.isNotEmpty) {
        _selectedBarTill = _availableBarTills.first;
        if (_selectedBarTill!.id != null) {
          await _saveSelectedBarTill(_selectedBarTill!.id!);
        }
      }
    } catch (e) {
      // If bars/tills can't be loaded, continue without them
      _error = 'Could not load bar/till assignments';
    }
  }

  Future<void> setSelectedBarTill(BarTill barTill) async {
    _selectedBarTill = barTill;
    if (barTill.id != null) {
      await _saveSelectedBarTill(barTill.id!);
    }
    notifyListeners();
  }

  Future<void> _saveSelectedBarTill(int barTillId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selected_bar_till_id', barTillId);
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _selectedBarTill = null;
    _availableBarTills = [];
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    final isLoggedIn = await _authService.isLoggedIn();
    if (isLoggedIn) {
      final token = await _authService.getAccessToken();
      if (token != null) {
        try {
          _user = await _authService.getCurrentUser(token);
          await _loadUserBarTills();
          notifyListeners();
        } catch (e) {
          await logout();
        }
      }
    }
  }
}
