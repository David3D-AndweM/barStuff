import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/inventory_service.dart';
import '../../services/api/product_service.dart';
import '../../models/inventory.dart';
import '../../models/product.dart';

class SupplierOrdersScreen extends StatefulWidget {
  const SupplierOrdersScreen({super.key});

  @override
  State<SupplierOrdersScreen> createState() => _SupplierOrdersScreenState();
}

class _SupplierOrdersScreenState extends State<SupplierOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final InventoryService _inventoryService = InventoryService();
  final ProductService _productService = ProductService();

  List<SupplierOrder> _pendingOrders = [];
  List<SupplierOrder> _receivedOrders = [];
  List<InventoryItem> _lowStockItems = [];
  Map<int, Product> _products = {};

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load supplier orders
      final ordersResult = await _inventoryService.getSupplierOrders();
      final allOrders = ((ordersResult['results'] ?? []) as List)
          .map((json) => SupplierOrder.fromJson(json as Map<String, dynamic>))
          .toList();

      // Separate by status
      final pending =
          allOrders.where((o) => o.status == 'pending').toList()
            ..sort((a, b) => a.orderDate.compareTo(b.orderDate));
      final received =
          allOrders.where((o) => o.status == 'received').toList()
            ..sort((a, b) => b.receivedDate!.compareTo(a.receivedDate!));

      // Load inventory to find low stock items
      final inventoryResult = await _inventoryService.getInventory();
      final inventory = (inventoryResult['results'] as List)
          .map((json) => InventoryItem.fromJson(json))
          .toList();

      final lowStock = inventory
          .where((item) =>
              item.quantity <= item.reorderLevel && item.quantity > 0)
          .toList();
      final outStock = inventory.where((item) => item.quantity == 0).toList();

      // Load products
      final productsResult = await _productService.getProducts();
      final products = (productsResult['results'] as List)
          .map((json) => Product.fromJson(json))
          .toList();

      Map<int, Product> productMap = {};
      for (var product in products) {
        productMap[product.id!] = product;
      }

      setState(() {
        _pendingOrders = pending;
        _receivedOrders = received;
        _lowStockItems = [...outStock, ...lowStock];
        _products = productMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showCreateOrderDialog() {
    final selectedItems = <int, double>{}; // productId -> quantity
    final searchController = TextEditingController();
    List<InventoryItem> searchResults = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(Icons.add_shopping_cart, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('Create Supplier Order'),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search products
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search Products',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (query) {
                      if (query.isEmpty) {
                        setState(() {
                          searchResults = [];
                        });
                        return;
                      }
                      setState(() {
                        searchResults = _lowStockItems.where((item) {
                          final product = _products[item.productId];
                          return product != null &&
                              product.name
                                  .toLowerCase()
                                  .contains(query.toLowerCase());
                        }).toList();
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Search Results
                  if (searchResults.isNotEmpty)
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final item = searchResults[index];
                          final product = _products[item.productId];
                          final isSelected =
                              selectedItems.containsKey(item.productId);

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item.quantity == 0
                                  ? Colors.red
                                  : Colors.orange,
                              child: Icon(
                                item.quantity == 0
                                    ? Icons.remove_circle
                                    : Icons.warning,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Text(product?.name ?? 'Unknown'),
                            subtitle: Text(
                                'Current: ${item.quantity} ${item.unit}'),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : null,
                            onTap: () {
                              if (isSelected) {
                                setState(() {
                                  selectedItems.remove(item.productId);
                                });
                              } else {
                                _showQuantityDialog(
                                    item, product, setState, selectedItems);
                              }
                            },
                          );
                        },
                      ),
                    ),

                  const Divider(height: 24),

                  // Selected Items
                  if (selectedItems.isNotEmpty) ...[
                    const Text(
                      'Selected Items',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: selectedItems.length,
                        itemBuilder: (context, index) {
                          final productId = selectedItems.keys.elementAt(index);
                          final quantity = selectedItems[productId]!;
                          final product = _products[productId];

                          return ListTile(
                            title: Text(product?.name ?? 'Unknown'),
                            subtitle: Text('Quantity: $quantity'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  selectedItems.remove(productId);
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: selectedItems.isEmpty
                    ? null
                    : () async {
                        try {
                          // Create supplier order
                          await _inventoryService.createSupplierOrder({
                            'supplier': 1, // Would select from suppliers list
                            'order_date': DateTime.now().toIso8601String(),
                            'expected_delivery':
                                DateTime.now()
                                    .add(const Duration(days: 7))
                                    .toIso8601String(),
                            'status': 'pending',
                            'total_amount': '0.00', // Would calculate from items
                            'notes':
                                'Order created for ${selectedItems.length} items',
                          });

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Supplier order created'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadData();
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Failed to create order: $e')),
                          );
                        }
                      },
                child: const Text('Create Order'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showQuantityDialog(InventoryItem item, Product? product,
      StateSetter parentSetState, Map<int, double> selectedItems) {
    final quantityController = TextEditingController(
      text: (item.reorderLevel * 2).toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Quantity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              product?.name ?? 'Unknown Product',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Current Stock: ${item.quantity} ${item.unit}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            Text(
              'Reorder Level: ${item.reorderLevel} ${item.unit}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              decoration: InputDecoration(
                labelText: 'Order Quantity',
                border: const OutlineInputBorder(),
                suffixText: item.unit,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = double.tryParse(quantityController.text) ?? 0;
              if (quantity > 0) {
                parentSetState(() {
                  selectedItems[item.productId] = quantity;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(SupplierOrder order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getOrderStatusColor(order.status),
              child: Icon(
                _getOrderStatusIcon(order.status),
                color: Colors.white,
              ),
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
              _buildDetailRow('Supplier', 'Supplier #${order.supplierId}'),
              _buildDetailRow('Status', order.status.toUpperCase()),
              _buildDetailRow(
                'Order Date',
                DateFormat('MMM d, y').format(DateTime.parse(order.orderDate)),
              ),
              _buildDetailRow(
                'Expected Delivery',
                DateFormat('MMM d, y')
                    .format(DateTime.parse(order.expectedDelivery)),
              ),
              if (order.receivedDate != null)
                _buildDetailRow(
                  'Received Date',
                  DateFormat('MMM d, y')
                      .format(DateTime.parse(order.receivedDate!)),
                ),
              const Divider(height: 24),
              _buildDetailRow(
                'Total Amount',
                '\$${order.totalAmount.toStringAsFixed(2)}',
              ),
              if (order.notes.isNotEmpty) ...[
                const Divider(height: 24),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(order.notes),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (order.status == 'pending')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _markAsReceived(order);
              },
              child: const Text('Mark as Received'),
            ),
        ],
      ),
    );
  }

  Future<void> _markAsReceived(SupplierOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Receipt'),
        content: Text(
          'Mark Order #${order.id} as received?\nThis will update inventory levels.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _inventoryService.updateSupplierOrder(
          order.id!,
          {
            'status': 'received',
            'received_date': DateTime.now().toIso8601String(),
          },
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order marked as received'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update order: $e')),
        );
      }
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

  Color _getOrderStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'received':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getOrderStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'received':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supplier Orders'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: 'Pending (${_pendingOrders.length})',
              icon: const Icon(Icons.pending),
            ),
            Tab(
              text: 'Received (${_receivedOrders.length})',
              icon: const Icon(Icons.check_circle),
            ),
            Tab(
              text: 'Reorder (${_lowStockItems.length})',
              icon: const Icon(Icons.warning),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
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
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingTab(),
                    _buildReceivedTab(),
                    _buildReorderTab(),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateOrderDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
      ),
    );
  }

  Widget _buildPendingTab() {
    if (_pendingOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pending_actions, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No pending orders',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pendingOrders.length,
      itemBuilder: (context, index) {
        final order = _pendingOrders[index];
        final daysUntilDelivery = DateTime.parse(order.expectedDelivery)
            .difference(DateTime.now())
            .inDays;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getOrderStatusColor(order.status),
              child: Icon(
                _getOrderStatusIcon(order.status),
                color: Colors.white,
              ),
            ),
            title: Text(
              'Order #${order.id}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Supplier #${order.supplierId}'),
                Text(
                  'Expected: ${DateFormat('MMM d').format(DateTime.parse(order.expectedDelivery))} ($daysUntilDelivery days)',
                  style: TextStyle(
                    color: daysUntilDelivery < 2 ? Colors.orange : Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getOrderStatusColor(order.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getOrderStatusColor(order.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            onTap: () => _showOrderDetails(order),
          ),
        );
      },
    );
  }

  Widget _buildReceivedTab() {
    if (_receivedOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No received orders',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _receivedOrders.take(20).length,
      itemBuilder: (context, index) {
        final order = _receivedOrders[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              child: const Icon(Icons.check_circle, color: Colors.white),
            ),
            title: Text(
              'Order #${order.id}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Supplier #${order.supplierId}'),
                if (order.receivedDate != null)
                  Text(
                    'Received: ${DateFormat('MMM d, y').format(DateTime.parse(order.receivedDate!))}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
              ],
            ),
            trailing: Text(
              '\$${order.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            onTap: () => _showOrderDetails(order),
          ),
        );
      },
    );
  }

  Widget _buildReorderTab() {
    if (_lowStockItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'All stock levels are good',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _lowStockItems.length,
      itemBuilder: (context, index) {
        final item = _lowStockItems[index];
        final product = _products[item.productId];
        final isOutOfStock = item.quantity == 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isOutOfStock ? Colors.red : Colors.orange,
              child: Icon(
                isOutOfStock ? Icons.remove_circle : Icons.warning,
                color: Colors.white,
              ),
            ),
            title: Text(
              product?.name ?? 'Product #${item.productId}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Current: ${item.quantity} ${item.unit}'),
                Text(
                  'Reorder at: ${item.reorderLevel} ${item.unit}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (isOutOfStock ? Colors.red : Colors.orange)
                    .withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isOutOfStock ? 'OUT' : 'LOW',
                style: TextStyle(
                  fontSize: 12,
                  color: isOutOfStock ? Colors.red : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
