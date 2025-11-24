import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/order_service.dart';
import '../../models/order.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  final OrderService _orderService = OrderService();
  Map<String, List<Order>> _tableOrders = {};
  bool _isLoading = false;
  String? _error;

  // Define available tables (this could come from backend in future)
  final List<String> _tables = List.generate(20, (index) => 'T${index + 1}');

  @override
  void initState() {
    super.initState();
    _loadTableOrders();
  }

  Future<void> _loadTableOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.id;

      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final result = await _orderService.getOrders();
      final allOrders = ((result['results'] ?? []) as List)
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter active orders by current waiter
      final myActiveOrders = allOrders
          .where((order) =>
              order.waiterId == currentUserId &&
              order.status != 'completed' &&
              order.status != 'cancelled')
          .toList();

      // Group orders by table
      Map<String, List<Order>> tableMap = {};
      for (var order in myActiveOrders) {
        final table = order.seatingInfo ?? 'No Table';
        if (!tableMap.containsKey(table)) {
          tableMap[table] = [];
        }
        tableMap[table]!.add(order);
      }

      setState(() {
        _tableOrders = tableMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getTableStatus(String table) {
    if (!_tableOrders.containsKey(table)) {
      return 'available';
    }

    final orders = _tableOrders[table]!;
    if (orders.any((o) => o.status == 'pending')) {
      return 'pending';
    } else if (orders.any((o) => o.status == 'preparing')) {
      return 'preparing';
    } else if (orders.any((o) => o.status == 'ready')) {
      return 'ready';
    }

    return 'available';
  }

  Color _getTableColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getTableIcon(String status) {
    switch (status) {
      case 'available':
        return Icons.check_circle;
      case 'pending':
        return Icons.hourglass_empty;
      case 'preparing':
        return Icons.kitchen;
      case 'ready':
        return Icons.room_service;
      default:
        return Icons.table_restaurant;
    }
  }

  void _showTableDetails(String table) {
    final orders = _tableOrders[table] ?? [];
    final status = _getTableStatus(table);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.table_restaurant,
              color: _getTableColor(status),
            ),
            const SizedBox(width: 8),
            Text('Table $table'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getTableColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: _getTableColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No active orders for this table',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else ...[
                const Text(
                  'Active Orders:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                ...orders.map((order) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getTableColor(order.status),
                          child: Text(
                            '${order.items.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text('Order #${order.id}'),
                        subtitle: Text(
                          '${order.status.toUpperCase()} • ${order.items.length} items',
                        ),
                        trailing: Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _showOrderDetails(order);
                        },
                      ),
                    )),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\$${orders.fold<double>(0, (sum, order) => sum + order.totalAmount).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (orders.isNotEmpty)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Navigate to new order screen with pre-selected table
                Navigator.pushNamed(
                  context,
                  '/products',
                  arguments: {'table': table},
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Order'),
            ),
        ],
      ),
    );
  }

  void _showOrderDetails(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order #${order.id} Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Table', order.seatingInfo ?? 'N/A'),
              _buildDetailRow('Status', order.status.toUpperCase()),
              _buildDetailRow('Till', 'Till #${order.bartillId}'),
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
                          child: Text(
                            '${item.quantity}x Product #${item.productId}',
                          ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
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
        title: const Text('My Tables'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTableOrders,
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
                        onPressed: _loadTableOrders,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Legend
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildLegendItem(
                              'Available', Colors.green, Icons.check_circle),
                          _buildLegendItem(
                              'Pending', Colors.orange, Icons.hourglass_empty),
                          _buildLegendItem(
                              'Preparing', Colors.blue, Icons.kitchen),
                          _buildLegendItem(
                              'Ready', Colors.purple, Icons.room_service),
                        ],
                      ),
                    ),

                    // Tables Grid
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1,
                        ),
                        itemCount: _tables.length,
                        itemBuilder: (context, index) {
                          final table = _tables[index];
                          final status = _getTableStatus(table);
                          final orders = _tableOrders[table] ?? [];
                          final totalAmount = orders.fold<double>(
                            0,
                            (sum, order) => sum + order.totalAmount,
                          );

                          return Card(
                            elevation: 3,
                            child: InkWell(
                              onTap: () => _showTableDetails(table),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: _getTableColor(status),
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _getTableIcon(status),
                                      color: _getTableColor(status),
                                      size: 32,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      table,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (orders.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        '${orders.length} order${orders.length > 1 ? "s" : ""}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        '\$${totalAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildLegendItem(String label, Color color, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
