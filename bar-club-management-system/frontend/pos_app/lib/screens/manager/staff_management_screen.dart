import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/user_service.dart';
import '../../services/api/order_service.dart';
import '../../models/user.dart';
import '../../models/order.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  final UserService _userService = UserService();
  final OrderService _orderService = OrderService();

  List<User> _staff = [];
  Map<int, int> _todayOrderCounts = {};
  Map<int, double> _todaySales = {};

  bool _isLoading = false;
  String? _error;
  String? _selectedRole;

  final Map<String, String> _roleLabels = {
    'WAITER': 'Waiter',
    'CASHIER': 'Cashier',
    'STOREMAN': 'Storeman',
  };

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load staff users (excluding owners and managers)
      final usersResult = await _userService.getUsers(role: _selectedRole);
      final allUsers = (usersResult['results'] as List)
          .map((json) => User.fromJson(json))
          .toList();

      // Filter to only operational staff
      final staff = allUsers
          .where((user) =>
              user.role == 'WAITER' ||
              user.role == 'CASHIER' ||
              user.role == 'STOREMAN')
          .toList();

      // Load today's orders for performance metrics
      final ordersResult = await _orderService.getOrders();
      final allOrders = (ordersResult['results'] as List)
          .map((json) => Order.fromJson(json))
          .toList();

      // Filter today's orders
      final today = DateTime.now();
      final todayOrders = allOrders.where((order) {
        final orderDate = order.createdAt;
        return orderDate?.year == today.year &&
            orderDate?.month == today.month &&
            orderDate?.day == today.day;
      }).toList();

      // Calculate staff metrics
      Map<int, int> orderCounts = {};
      Map<int, double> sales = {};

      for (var order in todayOrders) {
        if (order.waiterId != null) {
          orderCounts[order.waiterId!] = (orderCounts[order.waiterId!] ?? 0) + 1;
          if (order.status == 'completed') {
            sales[order.waiterId!] = (sales[order.waiterId!] ?? 0) + order.totalAmount;
          }
        }
      }

      setState(() {
        _staff = staff;
        _todayOrderCounts = orderCounts;
        _todaySales = sales;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showStaffDetails(User staff) {
    final todayOrders = _todayOrderCounts[staff.id] ?? 0;
    final todaySales = _todaySales[staff.id] ?? 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: staff.isActive ? AppTheme.primaryColor : Colors.grey,
              child: Text(
                staff.firstName.isNotEmpty
                    ? staff.firstName[0].toUpperCase()
                    : staff.username[0].toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.fullName.isNotEmpty ? staff.fullName : staff.username,
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    _roleLabels[staff.role] ?? staff.role,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Email', staff.email),
              _buildDetailRow('Username', staff.username),
              _buildDetailRow(
                'Status',
                staff.isActive ? 'Active' : 'Inactive',
              ),
              const Divider(height: 24),
              const Text(
                'Today\'s Performance:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Icon(Icons.receipt, color: AppTheme.primaryColor, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '$todayOrders',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Orders',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Icon(Icons.attach_money, color: Colors.green, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '\$${todaySales.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Sales',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (staff.isActive)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
              onPressed: () {
                Navigator.pop(context);
                _toggleStaffStatus(staff, false);
              },
              child: const Text('Deactivate'),
            )
          else
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              onPressed: () {
                Navigator.pop(context);
                _toggleStaffStatus(staff, true);
              },
              child: const Text('Activate'),
            ),
        ],
      ),
    );
  }

  Future<void> _toggleStaffStatus(User staff, bool isActive) async {
    try {
      await _userService.updateUser(staff.id, {
        'is_active': isActive,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Staff ${isActive ? "activated" : "deactivated"} successfully',
          ),
        ),
      );

      _loadStaff();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update staff: $e')),
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStaff,
          ),
        ],
      ),
      body: Column(
        children: [
          // Role Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Filter by Role',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Staff')),
                ..._roleLabels.entries.map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedRole = value;
                });
                _loadStaff();
              },
            ),
          ),

          // Staff List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Error: $_error'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadStaff,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _staff.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No staff members found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _staff.length,
                            itemBuilder: (context, index) {
                              final staff = _staff[index];
                              final todayOrders = _todayOrderCounts[staff.id] ?? 0;
                              final todaySales = _todaySales[staff.id] ?? 0;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: staff.isActive
                                        ? AppTheme.primaryColor
                                        : Colors.grey,
                                    child: Text(
                                      staff.firstName.isNotEmpty
                                          ? staff.firstName[0].toUpperCase()
                                          : staff.username[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  title: Text(
                                    staff.fullName.isNotEmpty
                                        ? staff.fullName
                                        : staff.username,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_roleLabels[staff.role] ?? staff.role),
                                      Text(
                                        'Today: $todayOrders orders • \$${todaySales.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        staff.isActive
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: staff.isActive
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                      const Icon(Icons.chevron_right),
                                    ],
                                  ),
                                  onTap: () => _showStaffDetails(staff),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
