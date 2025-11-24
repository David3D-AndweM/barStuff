import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/order_service.dart';
import '../../services/api/finance_service.dart';
import '../../services/api/user_service.dart';
import '../../models/order.dart';
import '../../models/finance.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();
  final FinanceService _financeService = FinanceService();
  final UserService _userService = UserService();

  bool _isLoading = false;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();

  // Sales data
  List<Order> _orders = [];
  double _totalSales = 0;
  int _totalOrders = 0;
  Map<String, double> _salesByWaiter = {};
  Map<String, double> _salesByTill = {};

  // Cash-ups data
  List<CashUp> _cashUps = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);

    try {
      // Load orders
      final ordersResult = await _orderService.getOrders();
      final allOrders = ((ordersResult['results'] ?? []) as List)
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter by date
      final filteredOrders = allOrders.where((order) {
        final orderDate = order.createdAt;
        return orderDate != null &&
            orderDate.isAfter(_startDate) &&
            orderDate.isBefore(_endDate);
      }).toList();

      // Calculate totals
      double total = 0;
      Map<String, double> byWaiter = {};
      Map<String, double> byTill = {};

      for (var order in filteredOrders) {
        if (order.status == 'completed') {
          total += order.totalAmount;

          // Group by waiter
          final waiterKey = 'Waiter #${order.waiterId}';
          byWaiter[waiterKey] = (byWaiter[waiterKey] ?? 0) + order.totalAmount;

          // Group by till
          final tillKey = 'Till #${order.bartillId}';
          byTill[tillKey] = (byTill[tillKey] ?? 0) + order.totalAmount;
        }
      }

      // Load cash-ups
      final cashUpsResult = await _financeService.getCashUps();
      final cashUps = ((cashUpsResult['results'] ?? []) as List)
          .map((json) => CashUp.fromJson(json as Map<String, dynamic>))
          .toList();

      setState(() {
        _orders = filteredOrders;
        _totalSales = total;
        _totalOrders = filteredOrders.where((o) => o.status == 'completed').length;
        _salesByWaiter = byWaiter;
        _salesByTill = byTill;
        _cashUps = cashUps;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading reports: $e')),
      );
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Sales', icon: Icon(Icons.attach_money)),
            Tab(text: 'Staff', icon: Icon(Icons.people)),
            Tab(text: 'Tills', icon: Icon(Icons.point_of_sale)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Period: ${DateFormat('MMM d').format(_startDate)} - ${DateFormat('MMM d, y').format(_endDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: _selectDateRange,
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
                      _buildSalesReport(),
                      _buildStaffReport(),
                      _buildTillReport(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSalesReport() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCard(
          'Total Sales',
          '\$${_totalSales.toStringAsFixed(2)}',
          Icons.attach_money,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          'Total Orders',
          '$_totalOrders',
          Icons.receipt,
          Colors.blue,
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          'Average Order',
          _totalOrders > 0
              ? '\$${(_totalSales / _totalOrders).toStringAsFixed(2)}'
              : '\$0.00',
          Icons.trending_up,
          Colors.orange,
        ),
        const SizedBox(height: 24),
        const Text(
          'Recent Orders',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._orders.take(10).map((order) => Card(
              child: ListTile(
                title: Text('Order #${order.id}'),
                subtitle: Text(
                  'Till #${order.bartillId} • ${order.status}',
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

  Widget _buildStaffReport() {
    final sortedWaiters = _salesByWaiter.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Sales by Waiter',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (sortedWaiters.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No sales data available')),
            ),
          )
        else
          ...sortedWaiters.map((entry) {
            final percentage = (_totalSales > 0)
                ? (entry.value / _totalSales * 100)
                : 0.0;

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

  Widget _buildTillReport() {
    final sortedTills = _salesByTill.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Sales by Till/Bar',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (sortedTills.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No sales data available')),
            ),
          )
        else
          ...sortedTills.map((entry) {
            final percentage = (_totalSales > 0)
                ? (entry.value / _totalSales * 100)
                : 0.0;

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
                            color: AppTheme.secondaryColor,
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
                      valueColor:
                          AlwaysStoppedAnimation(AppTheme.secondaryColor),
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
        const SizedBox(height: 24),
        const Text(
          'Cash-ups',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._cashUps.take(10).map((cashUp) => Card(
              child: ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: Text('Till #${cashUp.barTillId}'),
                subtitle: Text(
                  'Expected: \$${cashUp.expectedAmount.toStringAsFixed(2)}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${cashUp.actualAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      cashUp.variance >= 0 ? '+\$${cashUp.variance.toStringAsFixed(2)}' : '-\$${(-cashUp.variance).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: cashUp.variance >= 0 ? Colors.green : Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )),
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
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
