import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/order_service.dart';
import '../../services/api/store_service.dart';
import '../../models/order.dart';
import '../../models/store.dart';

class StoreOperationsScreen extends StatefulWidget {
  const StoreOperationsScreen({super.key});

  @override
  State<StoreOperationsScreen> createState() => _StoreOperationsScreenState();
}

class _StoreOperationsScreenState extends State<StoreOperationsScreen> {
  final OrderService _orderService = OrderService();
  final StoreService _storeService = StoreService();

  List<Store> _stores = [];
  List<BarTill> _barTills = [];
  List<Order> _todayOrders = [];

  bool _isLoading = false;
  String? _error;
  int? _selectedStoreId;

  // Today's metrics
  double _todaySales = 0;
  int _todayOrderCount = 0;
  int _activeOrders = 0;
  Map<String, int> _ordersByStatus = {};

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load stores
      final storesResult = await _storeService.getStores();
      final stores = (storesResult['results'] as List)
          .map((json) => Store.fromJson(json))
          .where((store) => store.isActive)
          .toList();

      // Set default store if not selected
      if (_selectedStoreId == null && stores.isNotEmpty) {
        _selectedStoreId = stores.first.id;
      }

      // Load bar/tills for selected store
      List<BarTill> barTills = [];
      if (_selectedStoreId != null) {
        final tillsResult = await _storeService.getBarTills(storeId: _selectedStoreId!);
        barTills = (tillsResult['results'] as List)
            .map((json) => BarTill.fromJson(json))
            .toList();
      }

      // Load today's orders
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

      // Calculate metrics
      double sales = 0;
      int orderCount = 0;
      int active = 0;
      Map<String, int> statusCounts = {
        'pending': 0,
        'preparing': 0,
        'ready': 0,
        'completed': 0,
        'cancelled': 0,
      };

      for (var order in todayOrders) {
        if (order.status == 'completed') {
          sales += order.totalAmount;
          orderCount++;
        }
        if (order.status != 'completed' && order.status != 'cancelled') {
          active++;
        }
        statusCounts[order.status] = (statusCounts[order.status] ?? 0) + 1;
      }

      setState(() {
        _stores = stores;
        _barTills = barTills;
        _todayOrders = todayOrders;
        _todaySales = sales;
        _todayOrderCount = orderCount;
        _activeOrders = active;
        _ordersByStatus = statusCounts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showBarTillStatus(BarTill barTill) {
    final tillOrders = _todayOrders
        .where((order) => order.bartillId == barTill.id)
        .toList();

    final tillSales = tillOrders
        .where((o) => o.status == 'completed')
        .fold<double>(0, (sum, order) => sum + order.totalAmount);

    final activeOrderCount = tillOrders
        .where((o) => o.status != 'completed' && o.status != 'cancelled')
        .length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.point_of_sale,
              color: barTill.isActive ? AppTheme.primaryColor : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(barTill.name),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatRow('Status', barTill.isActive ? 'Active' : 'Inactive'),
              _buildStatRow('Type', barTill.type),
              const Divider(height: 24),
              const Text(
                'Today\'s Performance:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _buildStatRow('Total Sales', '\$${tillSales.toStringAsFixed(2)}'),
              _buildStatRow('Orders Completed', '${tillOrders.where((o) => o.status == "completed").length}'),
              _buildStatRow('Active Orders', '$activeOrderCount'),
              const Divider(height: 24),
              if (tillOrders.isNotEmpty) ...[
                const Text(
                  'Recent Orders:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                ...tillOrders.take(5).map((order) => Card(
                      margin: const EdgeInsets.only(bottom: 4),
                      child: ListTile(
                        dense: true,
                        title: Text('Order #${order.id}'),
                        subtitle: Text(order.status.toUpperCase()),
                        trailing: Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Operations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStoreData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadStoreData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Store Selector
                      if (_stores.length > 1)
                        DropdownButtonFormField<int>(
                          value: _selectedStoreId,
                          decoration: const InputDecoration(
                            labelText: 'Select Store',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.store),
                          ),
                          items: _stores.map((store) {
                            return DropdownMenuItem(
                              value: store.id,
                              child: Text(store.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStoreId = value;
                            });
                            _loadStoreData();
                          },
                        ),
                      const SizedBox(height: 24),

                      // Today's Summary
                      const Text(
                        'Today\'s Summary',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              'Sales',
                              '\$${_todaySales.toStringAsFixed(2)}',
                              Icons.attach_money,
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              'Orders',
                              '$_todayOrderCount',
                              Icons.receipt,
                              Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              'Active',
                              '$_activeOrders',
                              Icons.pending_actions,
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              'Avg Order',
                              _todayOrderCount > 0
                                  ? '\$${(_todaySales / _todayOrderCount).toStringAsFixed(2)}'
                                  : '\$0.00',
                              Icons.trending_up,
                              Colors.purple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Order Status Breakdown
                      const Text(
                        'Order Status',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildStatusRow('Pending', _ordersByStatus['pending'] ?? 0, Colors.orange),
                              const Divider(),
                              _buildStatusRow('Preparing', _ordersByStatus['preparing'] ?? 0, Colors.blue),
                              const Divider(),
                              _buildStatusRow('Ready', _ordersByStatus['ready'] ?? 0, Colors.green),
                              const Divider(),
                              _buildStatusRow('Completed', _ordersByStatus['completed'] ?? 0, Colors.grey),
                              const Divider(),
                              _buildStatusRow('Cancelled', _ordersByStatus['cancelled'] ?? 0, Colors.red),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Bars/Tills Status
                      const Text(
                        'Bars/Tills Status',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (_barTills.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No bars/tills found for this store'),
                            ),
                          ),
                        )
                      else
                        ..._barTills.map((barTill) {
                          final tillOrders = _todayOrders
                              .where((order) => order.bartillId == barTill.id)
                              .length;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: barTill.isActive
                                    ? AppTheme.primaryColor
                                    : Colors.grey,
                                child: const Icon(
                                  Icons.point_of_sale,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                barTill.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${barTill.type} • ${barTill.isActive ? "Active" : "Inactive"}',
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$tillOrders orders',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'today',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () => _showBarTillStatus(barTill),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String status, int count, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              status,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
