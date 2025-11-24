import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/order_service.dart';
import '../../services/api/user_service.dart';
import '../../models/order.dart';

class DailyReportsScreen extends StatefulWidget {
  const DailyReportsScreen({super.key});

  @override
  State<DailyReportsScreen> createState() => _DailyReportsScreenState();
}

class _DailyReportsScreenState extends State<DailyReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();
  final UserService _userService = UserService();

  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();

  // Daily metrics
  List<Order> _orders = [];
  double _totalSales = 0;
  int _totalOrders = 0;
  double _averageOrder = 0;
  Map<String, double> _salesByHour = {};
  Map<String, double> _salesByWaiter = {};
  Map<String, int> _ordersByStatus = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDailyReport();
  }

  Future<void> _loadDailyReport() async {
    setState(() => _isLoading = true);

    try {
      // Load orders
      final ordersResult = await _orderService.getOrders();
      final allOrders = (ordersResult['results'] as List)
          .map((json) => Order.fromJson(json))
          .toList();

      // Filter by selected date
      final filteredOrders = allOrders.where((order) {
        final orderDate = order.createdAt;
        return orderDate?.year == _selectedDate.year &&
            orderDate?.month == _selectedDate.month &&
            orderDate?.day == _selectedDate.day;
      }).toList();

      // Calculate totals
      double total = 0;
      Map<String, double> byHour = {};
      Map<String, double> byWaiter = {};
      Map<String, int> byStatus = {
        'pending': 0,
        'preparing': 0,
        'ready': 0,
        'completed': 0,
        'cancelled': 0,
      };

      for (var order in filteredOrders) {
        // Total sales (only completed)
        if (order.status == 'completed') {
          total += order.totalAmount;
        }

        // Sales by hour
        final orderTime = order.createdAt;
        final hourKey = '${orderTime?.hour ?? 0}:00';
        byHour[hourKey] = (byHour[hourKey] ?? 0) + order.totalAmount;

        // Sales by waiter
        final waiterKey = 'Waiter #${order.waiterId}';
        if (order.status == 'completed') {
          byWaiter[waiterKey] = (byWaiter[waiterKey] ?? 0) + order.totalAmount;
        }

        // Orders by status
        byStatus[order.status] = (byStatus[order.status] ?? 0) + 1;
      }

      final completedCount = byStatus['completed'] ?? 0;
      final avgOrder = completedCount > 0 ? total / completedCount : 0.0;

      setState(() {
        _orders = filteredOrders;
        _totalSales = total;
        _totalOrders = completedCount;
        _averageOrder = avgOrder.toDouble();
        _salesByHour = byHour;
        _salesByWaiter = byWaiter;
        _ordersByStatus = byStatus;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading report: $e')),
      );
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _loadDailyReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Reports'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Hourly', icon: Icon(Icons.schedule)),
            Tab(text: 'Staff', icon: Icon(Icons.people)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDailyReport,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Date Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d, y').format(_selectedDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.edit),
                        label: const Text('Change'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildHourlyTab(),
                      _buildStaffTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary Cards
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Sales',
                '\$${_totalSales.toStringAsFixed(2)}',
                Icons.attach_money,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Orders',
                '$_totalOrders',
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
              child: _buildSummaryCard(
                'Average Order',
                '\$${_averageOrder.toStringAsFixed(2)}',
                Icons.trending_up,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Active',
                '${(_ordersByStatus['pending'] ?? 0) + (_ordersByStatus['preparing'] ?? 0) + (_ordersByStatus['ready'] ?? 0)}',
                Icons.pending_actions,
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
                _buildStatusRow(
                  'Completed',
                  _ordersByStatus['completed'] ?? 0,
                  Colors.green,
                ),
                const Divider(),
                _buildStatusRow(
                  'Ready',
                  _ordersByStatus['ready'] ?? 0,
                  Colors.purple,
                ),
                const Divider(),
                _buildStatusRow(
                  'Preparing',
                  _ordersByStatus['preparing'] ?? 0,
                  Colors.blue,
                ),
                const Divider(),
                _buildStatusRow(
                  'Pending',
                  _ordersByStatus['pending'] ?? 0,
                  Colors.orange,
                ),
                const Divider(),
                _buildStatusRow(
                  'Cancelled',
                  _ordersByStatus['cancelled'] ?? 0,
                  Colors.red,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Recent Orders
        const Text(
          'Recent Orders',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._orders.take(10).map((order) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getStatusColor(order.status),
                  child: Icon(
                    _getStatusIcon(order.status),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text('Order #${order.id}'),
                subtitle: Text(
                  'Table ${order.seatingInfo ?? "N/A"} • ${DateFormat('HH:mm').format(order.createdAt ?? DateTime.now())}',
                ),
                trailing: Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildHourlyTab() {
    final sortedHours = _salesByHour.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Sales by Hour',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (sortedHours.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No sales data for this date')),
            ),
          )
        else
          ...sortedHours.map((entry) {
            final percentage =
                _totalSales > 0 ? (entry.value / _totalSales * 100) : 0.0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '\$${entry.value.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${percentage.toStringAsFixed(1)}% of daily sales',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildStaffTab() {
    final sortedWaiters = _salesByWaiter.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Sales by Staff',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (sortedWaiters.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No sales data for this date')),
            ),
          )
        else
          ...sortedWaiters.map((entry) {
            final percentage =
                _totalSales > 0 ? (entry.value / _totalSales * 100) : 0.0;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '\$${entry.value.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${percentage.toStringAsFixed(1)}% of total sales',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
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
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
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
            Text(status, style: const TextStyle(fontSize: 16)),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'preparing':
        return Icons.kitchen;
      case 'ready':
        return Icons.room_service;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
