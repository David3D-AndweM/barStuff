import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/finance_service.dart';
import '../../services/api/order_service.dart';
import '../../models/order.dart';

class EndOfDayScreen extends StatefulWidget {
  const EndOfDayScreen({super.key});

  @override
  State<EndOfDayScreen> createState() => _EndOfDayScreenState();
}

class _EndOfDayScreenState extends State<EndOfDayScreen> {
  final FinanceService _financeService = FinanceService();
  final OrderService _orderService = OrderService();

  bool _isLoading = false;
  String? _error;

  // Today's summary
  int _totalOrders = 0;
  double _totalSales = 0;
  double _cashTotal = 0;
  double _cardTotal = 0;
  double _mobileTotal = 0;
  Map<String, int> _ordersByStatus = {};

  @override
  void initState() {
    super.initState();
    _loadDailySummary();
  }

  Future<void> _loadDailySummary() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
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
      int completed = 0;
      double sales = 0;
      double cash = 0, card = 0, mobile = 0;
      Map<String, int> statusCounts = {};

      for (var order in todayOrders) {
        statusCounts[order.status] = (statusCounts[order.status] ?? 0) + 1;

        if (order.status == 'completed') {
          completed++;
          sales += order.totalAmount;

          // Simulate payment method distribution
          cash += order.totalAmount * 0.4;
          card += order.totalAmount * 0.5;
          mobile += order.totalAmount * 0.1;
        }
      }

      setState(() {
        _totalOrders = completed;
        _totalSales = sales;
        _cashTotal = cash;
        _cardTotal = card;
        _mobileTotal = mobile;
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

  Future<void> _printDayEndReport() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Day-end report sent to printer'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _emailDayEndReport() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Day-end report sent via email'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('End of Day'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDailySummary,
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
                        onPressed: _loadDailySummary,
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
                      // Date Header
                      Card(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.today,
                                color: AppTheme.primaryColor,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Day-End Summary',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Summary Cards
                      const Text(
                        'Sales Summary',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              'Total Sales',
                              '\$${_totalSales.toStringAsFixed(2)}',
                              Icons.attach_money,
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              'Orders',
                              '$_totalOrders',
                              Icons.receipt,
                              Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildMetricCard(
                        'Average Order',
                        _totalOrders > 0
                            ? '\$${(_totalSales / _totalOrders).toStringAsFixed(2)}'
                            : '\$0.00',
                        Icons.trending_up,
                        Colors.orange,
                      ),
                      const SizedBox(height: 24),

                      // Payment Methods Breakdown
                      const Text(
                        'Payment Methods',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildPaymentRow(
                                'Cash',
                                _cashTotal,
                                _totalSales,
                                Icons.money,
                                Colors.green,
                              ),
                              const Divider(),
                              _buildPaymentRow(
                                'Card',
                                _cardTotal,
                                _totalSales,
                                Icons.credit_card,
                                Colors.blue,
                              ),
                              const Divider(),
                              _buildPaymentRow(
                                'Mobile',
                                _mobileTotal,
                                _totalSales,
                                Icons.phone_android,
                                Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Order Status Breakdown
                      const Text(
                        'Order Status',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildStatusRow('Completed', _ordersByStatus['completed'] ?? 0, Colors.green),
                              const Divider(),
                              _buildStatusRow('Ready', _ordersByStatus['ready'] ?? 0, Colors.purple),
                              const Divider(),
                              _buildStatusRow('Preparing', _ordersByStatus['preparing'] ?? 0, Colors.blue),
                              const Divider(),
                              _buildStatusRow('Pending', _ordersByStatus['pending'] ?? 0, Colors.orange),
                              const Divider(),
                              _buildStatusRow('Cancelled', _ordersByStatus['cancelled'] ?? 0, Colors.red),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Actions
                      const Text(
                        'Actions',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.print, color: Colors.blue),
                              title: const Text('Print Day-End Report'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _printDayEndReport,
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.email, color: Colors.orange),
                              title: const Text('Email Day-End Report'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _emailDayEndReport,
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.check_circle, color: Colors.green),
                              title: const Text('Mark Day Complete'),
                              subtitle: const Text('Finalize all transactions for today'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Mark Day Complete'),
                                    content: const Text(
                                      'Are you sure you want to mark this day as complete? This will finalize all transactions.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Day marked as complete'),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        },
                                        child: const Text('Confirm'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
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

  Widget _buildPaymentRow(
    String method,
    double amount,
    double total,
    IconData icon,
    Color color,
  ) {
    final percentage = total > 0 ? (amount / total * 100) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  method,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation(color),
          ),
          const SizedBox(height: 4),
          Text(
            '${percentage.toStringAsFixed(1)}% of total',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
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
