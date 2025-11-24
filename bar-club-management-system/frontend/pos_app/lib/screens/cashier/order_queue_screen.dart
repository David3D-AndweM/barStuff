import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/order_service.dart';
import '../../models/order.dart';

class OrderQueueScreen extends StatefulWidget {
  const OrderQueueScreen({super.key});

  @override
  State<OrderQueueScreen> createState() => _OrderQueueScreenState();
}

class _OrderQueueScreenState extends State<OrderQueueScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();

  List<Order> _preparingOrders = [];
  List<Order> _readyOrders = [];
  List<Order> _completedOrders = [];

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _orderService.getOrders();
      final allOrders = ((result['results'] ?? []) as List)
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter today's orders
      final today = DateTime.now();
      final todayOrders = allOrders.where((order) {
        final orderDate = order.createdAt;
        return orderDate?.year == today.year &&
            orderDate?.month == today.month &&
            orderDate?.day == today.day;
      }).toList();

      // Categorize orders
      final preparing = todayOrders
          .where((o) => o.status == 'preparing')
          .toList()
        ..sort((a, b) => (a.createdAt?.compareTo(b.createdAt ?? DateTime.now()) ?? 0));

      final ready = todayOrders
          .where((o) => o.status == 'ready')
          .toList()
        ..sort((a, b) => (a.createdAt?.compareTo(b.createdAt ?? DateTime.now()) ?? 0));

      final completed = todayOrders
          .where((o) => o.status == 'completed')
          .toList()
        ..sort((a, b) => (b.createdAt?.compareTo(a.createdAt ?? DateTime.now()) ?? 0)); // Newest first

      setState(() {
        _preparingOrders = preparing;
        _readyOrders = ready;
        _completedOrders = completed;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showOrderDetails(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getStatusColor(order.status),
              child: Icon(_getStatusIcon(order.status), color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text('Order #${order.id}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Table', order.seatingInfo ?? 'N/A'),
              _buildDetailRow('Waiter', 'Waiter #${order.waiterId}'),
              _buildDetailRow('Status', order.status.toUpperCase()),
              _buildDetailRow(
                'Time',
                DateFormat('HH:mm').format(order.createdAt ?? DateTime.now()),
              ),
              _buildDetailRow(
                'Wait Time',
                _getWaitTime(order.createdAt ?? DateTime.now()),
              ),
              const Divider(height: 24),
              const Text(
                'Items:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${item.quantity}x Product #${item.productId}'),
                        ),
                        Text(
                          '\$${(item.quantity * item.unitPrice).toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '\$${order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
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

  String _getWaitTime(DateTime createdAt) {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inHours > 0) {
      return '${diff.inHours}h ${diff.inMinutes % 60}m';
    } else {
      return '${diff.inMinutes}m';
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'preparing':
        return Icons.kitchen;
      case 'ready':
        return Icons.check_circle;
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Queue'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: 'Preparing (${_preparingOrders.length})',
              icon: const Icon(Icons.kitchen),
            ),
            Tab(
              text: 'Ready (${_readyOrders.length})',
              icon: const Icon(Icons.check_circle),
            ),
            Tab(
              text: 'Completed',
              icon: const Icon(Icons.done_all),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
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
                        onPressed: _loadOrders,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOrdersList(_preparingOrders, 'preparing'),
                    _buildOrdersList(_readyOrders, 'ready'),
                    _buildOrdersList(_completedOrders.take(20).toList(), 'completed'),
                  ],
                ),
    );
  }

  Widget _buildOrdersList(List<Order> orders, String statusFilter) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getStatusIcon(statusFilter),
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${statusFilter} orders',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final waitTime = _getWaitTime(order.createdAt ?? DateTime.now());
        final waitMinutes = DateTime.now()
            .difference(order.createdAt ?? DateTime.now())
            .inMinutes;

        Color urgencyColor = Colors.green;
        if (waitMinutes > 30) {
          urgencyColor = Colors.red;
        } else if (waitMinutes > 15) {
          urgencyColor = Colors.orange;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => _showOrderDetails(order),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _getStatusColor(order.status),
                        child: Icon(
                          _getStatusIcon(order.status),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #${order.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: urgencyColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        size: 14,
                                        color: urgencyColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        waitTime,
                                        style: TextStyle(
                                          color: urgencyColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Table ${order.seatingInfo ?? "N/A"} • ${order.items.length} items',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Waiter #${order.waiterId}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '\$${order.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
