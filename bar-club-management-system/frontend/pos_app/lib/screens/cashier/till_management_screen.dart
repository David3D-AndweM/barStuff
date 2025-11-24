import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/finance_service.dart';
import '../../services/api/order_service.dart';
import '../../models/finance.dart';
import '../../models/order.dart';

class TillManagementScreen extends StatefulWidget {
  const TillManagementScreen({super.key});

  @override
  State<TillManagementScreen> createState() => _TillManagementScreenState();
}

class _TillManagementScreenState extends State<TillManagementScreen> {
  final FinanceService _financeService = FinanceService();
  final OrderService _orderService = OrderService();

  bool _isLoading = false;
  String? _error;

  // Till session data
  TillSession? _currentSession;
  List<Order> _sessionOrders = [];
  double _cashInTill = 0;
  double _cardPayments = 0;
  double _mobilePayments = 0;
  int _transactionCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTillData();
  }

  Future<void> _loadTillData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load till sessions
      final sessionsResult = await _financeService.getTillSessions();
      final sessions = ((sessionsResult['results'] ?? []) as List)
          .map((json) => TillSession.fromJson(json as Map<String, dynamic>))
          .toList();

      // Find current user's active session
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.id;

      TillSession? activeSession;
      try {
        activeSession = sessions.firstWhere(
          (s) => s.cashierId == currentUserId && s.status == 'active',
        );
      } catch (e) {
        activeSession = null;
      }

      // Load today's orders if session exists
      List<Order> sessionOrders = [];
      double cash = 0, card = 0, mobile = 0;
      int transactions = 0;

      if (activeSession != null) {
        final ordersResult = await _orderService.getOrders();
        final allOrders = ((ordersResult['results'] ?? []) as List)
            .map((json) => Order.fromJson(json as Map<String, dynamic>))
            .toList();

        // Filter orders for this session (today's completed orders)
        final sessionStart = DateTime.parse(activeSession.startTime);
        sessionOrders = allOrders.where((order) {
          final orderTime = order.createdAt;
          return order.status == 'completed' &&
              (orderTime?.isAfter(sessionStart) ?? false);
        }).toList();

        transactions = sessionOrders.length;

        // Calculate payment method totals (simulated - would come from payments API)
        for (var order in sessionOrders) {
          // Simulate payment method distribution
          cash += order.totalAmount * 0.4; // 40% cash
          card += order.totalAmount * 0.5; // 50% card
          mobile += order.totalAmount * 0.1; // 10% mobile
        }
      }

      setState(() {
        _currentSession = activeSession;
        _sessionOrders = sessionOrders;
        _cashInTill = cash + (activeSession?.openingBalance ?? 0);
        _cardPayments = card;
        _mobilePayments = mobile;
        _transactionCount = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openTill() async {
    final openingBalanceController = TextEditingController(text: '100.00');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Open Till'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter opening cash balance:'),
            const SizedBox(height: 16),
            TextField(
              controller: openingBalanceController,
              decoration: const InputDecoration(
                labelText: 'Opening Balance',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open Till'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final openingBalance = double.parse(openingBalanceController.text);

        await _financeService.createTillSession({
          'cashier': authProvider.user?.id,
          'bar_till': 1, // Would be selected from available tills
          'opening_balance': openingBalance.toStringAsFixed(2),
          'status': 'active',
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Till opened successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadTillData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open till: $e')),
        );
      }
    }
  }

  Future<void> _closeTill() async {
    if (_currentSession == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Till'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to close the till?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow('Opening Balance', '\$${_currentSession!.openingBalance.toStringAsFixed(2)}'),
            _buildSummaryRow('Cash Sales', '\$${(_cashInTill - _currentSession!.openingBalance).toStringAsFixed(2)}'),
            _buildSummaryRow('Card Payments', '\$${_cardPayments.toStringAsFixed(2)}'),
            _buildSummaryRow('Mobile Payments', '\$${_mobilePayments.toStringAsFixed(2)}'),
            const Divider(),
            _buildSummaryRow(
              'Total in Till',
              '\$${_cashInTill.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Close Till'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _financeService.updateTillSession(
          _currentSession!.id!,
          {
            'closing_balance': _cashInTill.toStringAsFixed(2),
            'status': 'closed',
          },
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Till closed successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadTillData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to close till: $e')),
        );
      }
    }
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSales = _cashInTill - (_currentSession?.openingBalance ?? 0) +
        _cardPayments +
        _mobilePayments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Till Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTillData,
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
                        onPressed: _loadTillData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _currentSession == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.point_of_sale,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Active Till Session',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Open a till to start processing payments',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _openTill,
                            icon: const Icon(Icons.lock_open),
                            label: const Text('Open Till'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Status Banner
                          Card(
                            color: Colors.green[50],
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green[700], size: 32),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Till is Open',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        Text(
                                          'Since ${DateFormat('HH:mm').format(DateTime.parse(_currentSession!.startTime))}',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _closeTill,
                                    icon: const Icon(Icons.lock),
                                    label: const Text('Close Till'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Summary Cards
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricCard(
                                  'Cash in Till',
                                  '\$${_cashInTill.toStringAsFixed(2)}',
                                  Icons.money,
                                  Colors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetricCard(
                                  'Transactions',
                                  '$_transactionCount',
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
                                  'Card Payments',
                                  '\$${_cardPayments.toStringAsFixed(2)}',
                                  Icons.credit_card,
                                  Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetricCard(
                                  'Mobile',
                                  '\$${_mobilePayments.toStringAsFixed(2)}',
                                  Icons.phone_android,
                                  Colors.purple,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Session Summary
                          const Text(
                            'Session Summary',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildSummaryRow(
                                    'Opening Balance',
                                    '\$${_currentSession!.openingBalance.toStringAsFixed(2)}',
                                  ),
                                  const Divider(),
                                  _buildSummaryRow(
                                    'Cash Sales',
                                    '\$${(_cashInTill - _currentSession!.openingBalance).toStringAsFixed(2)}',
                                  ),
                                  _buildSummaryRow(
                                    'Card Payments',
                                    '\$${_cardPayments.toStringAsFixed(2)}',
                                  ),
                                  _buildSummaryRow(
                                    'Mobile Payments',
                                    '\$${_mobilePayments.toStringAsFixed(2)}',
                                  ),
                                  const Divider(),
                                  _buildSummaryRow(
                                    'Total Sales',
                                    '\$${totalSales.toStringAsFixed(2)}',
                                    isTotal: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Recent Transactions
                          const Text(
                            'Recent Transactions',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          if (_sessionOrders.isEmpty)
                            const Card(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(child: Text('No transactions yet')),
                              ),
                            )
                          else
                            ..._sessionOrders.take(10).map((order) => Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: Colors.green,
                                      child: Icon(Icons.check, color: Colors.white),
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
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
