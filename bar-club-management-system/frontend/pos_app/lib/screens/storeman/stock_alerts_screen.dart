import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/inventory_service.dart';
import '../../services/api/product_service.dart';
import '../../models/inventory.dart';
import '../../models/product.dart';

class StockAlertsScreen extends StatefulWidget {
  const StockAlertsScreen({super.key});

  @override
  State<StockAlertsScreen> createState() => _StockAlertsScreenState();
}

class _StockAlertsScreenState extends State<StockAlertsScreen> {
  final InventoryService _inventoryService = InventoryService();
  final ProductService _productService = ProductService();

  List<InventoryItem> _outOfStockItems = [];
  List<InventoryItem> _lowStockItems = [];
  List<InventoryItem> _criticalItems = [];
  Map<int, Product> _products = {};

  bool _isLoading = false;
  String? _error;

  int _totalAlerts = 0;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load inventory
      final inventoryResult = await _inventoryService.getInventory();
      final inventory = (inventoryResult['results'] as List)
          .map((json) => InventoryItem.fromJson(json))
          .toList();

      // Load products
      final productsResult = await _productService.getProducts();
      final products = (productsResult['results'] as List)
          .map((json) => Product.fromJson(json))
          .toList();

      // Create product map for quick lookup
      Map<int, Product> productMap = {};
      for (var product in products) {
        productMap[product.id!] = product;
      }

      // Categorize inventory items
      List<InventoryItem> outOfStock = [];
      List<InventoryItem> lowStock = [];
      List<InventoryItem> critical = [];

      for (var item in inventory) {
        if (item.quantity == 0) {
          outOfStock.add(item);
        } else if (item.quantity <= (item.reorderLevel * 0.5)) {
          // Critical: 50% or below reorder level
          critical.add(item);
        } else if (item.quantity <= item.reorderLevel) {
          lowStock.add(item);
        }
      }

      // Sort by severity/quantity
      outOfStock.sort((a, b) => a.productId.compareTo(b.productId));
      critical.sort((a, b) => a.quantity.compareTo(b.quantity));
      lowStock.sort((a, b) => a.quantity.compareTo(b.quantity));

      setState(() {
        _outOfStockItems = outOfStock;
        _lowStockItems = lowStock;
        _criticalItems = critical;
        _products = productMap;
        _totalAlerts = outOfStock.length + lowStock.length + critical.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showItemDetails(InventoryItem item) {
    final product = _products[item.productId];
    final severity = item.quantity == 0
        ? 'Out of Stock'
        : item.quantity <= (item.reorderLevel * 0.5)
            ? 'Critical'
            : 'Low Stock';
    final severityColor = item.quantity == 0
        ? Colors.red
        : item.quantity <= (item.reorderLevel * 0.5)
            ? Colors.deepOrange
            : Colors.orange;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              item.quantity == 0
                  ? Icons.remove_circle
                  : Icons.warning_amber_rounded,
              color: severityColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                product?.name ?? 'Product #${item.productId}',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Alert Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning, size: 16, color: severityColor),
                    const SizedBox(width: 4),
                    Text(
                      severity.toUpperCase(),
                      style: TextStyle(
                        color: severityColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stock Information
              _buildDetailRow('Current Stock', '${item.quantity} ${item.unit}'),
              _buildDetailRow('Reorder Level', '${item.reorderLevel} ${item.unit}'),
              _buildDetailRow(
                'Stock Deficit',
                '${(item.reorderLevel - item.quantity).toStringAsFixed(1)} ${item.unit}',
              ),

              if (product != null) ...[
                const Divider(height: 24),
                _buildDetailRow('Category', product.category),
                _buildDetailRow('Price', '\$${product.price.toStringAsFixed(2)}'),
                _buildDetailRow(
                  'Value Needed',
                  '\$${((item.reorderLevel - item.quantity) * product.price).toStringAsFixed(2)}',
                ),
              ],

              const Divider(height: 24),

              // Recommendations
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, size: 16, color: Colors.blue[700]),
                        const SizedBox(width: 4),
                        Text(
                          'Recommended Action',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.quantity == 0
                          ? 'URGENT: Order ${(item.reorderLevel * 2).toStringAsFixed(0)} ${item.unit} immediately'
                          : item.quantity <= (item.reorderLevel * 0.5)
                              ? 'Order ${(item.reorderLevel * 1.5).toStringAsFixed(0)} ${item.unit} as soon as possible'
                              : 'Order ${item.reorderLevel.toStringAsFixed(0)} ${item.unit} within 1-2 days',
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                  ],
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
          ElevatedButton.icon(
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Create Order'),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Navigate to Supplier Orders to create order for ${product?.name ?? 'this item'}'),
                  action: SnackBarAction(
                    label: 'Go',
                    onPressed: () {
                      // Would navigate to supplier orders screen
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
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

  void _dismissAlert(InventoryItem item) async {
    final product = _products[item.productId];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dismiss Alert'),
        content: Text(
          'Dismiss stock alert for ${product?.name ?? 'this item'}?\n\nNote: The alert will reappear when data is refreshed if stock is still low.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _outOfStockItems.remove(item);
        _criticalItems.remove(item);
        _lowStockItems.remove(item);
        _totalAlerts--;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alert dismissed'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Color _getAlertColor(InventoryItem item) {
    if (item.quantity == 0) return Colors.red;
    if (item.quantity <= (item.reorderLevel * 0.5)) return Colors.deepOrange;
    return Colors.orange;
  }

  IconData _getAlertIcon(InventoryItem item) {
    if (item.quantity == 0) return Icons.remove_circle;
    if (item.quantity <= (item.reorderLevel * 0.5)) {
      return Icons.warning_amber_rounded;
    }
    return Icons.warning;
  }

  String _getAlertLabel(InventoryItem item) {
    if (item.quantity == 0) return 'OUT';
    if (item.quantity <= (item.reorderLevel * 0.5)) return 'CRITICAL';
    return 'LOW';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Stock Alerts'),
            if (_totalAlerts > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_totalAlerts',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAlerts,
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
                        onPressed: _loadAlerts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _totalAlerts == 0
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 64,
                            color: Colors.green[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Stock Alerts',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'All stock levels are good',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          // Summary Cards
                          Container(
                            padding: const EdgeInsets.all(16),
                            color: Colors.grey[100],
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildSummaryCard(
                                    'Out of Stock',
                                    _outOfStockItems.length.toString(),
                                    Icons.remove_circle,
                                    Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSummaryCard(
                                    'Critical',
                                    _criticalItems.length.toString(),
                                    Icons.warning_amber_rounded,
                                    Colors.deepOrange,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSummaryCard(
                                    'Low Stock',
                                    _lowStockItems.length.toString(),
                                    Icons.warning,
                                    Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Out of Stock Section
                          if (_outOfStockItems.isNotEmpty) ...[
                            _buildSectionHeader('Out of Stock', Colors.red,
                                _outOfStockItems.length),
                            ..._outOfStockItems.map((item) => _buildAlertCard(item)),
                          ],

                          // Critical Section
                          if (_criticalItems.isNotEmpty) ...[
                            _buildSectionHeader('Critical Stock Levels',
                                Colors.deepOrange, _criticalItems.length),
                            ..._criticalItems.map((item) => _buildAlertCard(item)),
                          ],

                          // Low Stock Section
                          if (_lowStockItems.isNotEmpty) ...[
                            _buildSectionHeader(
                                'Low Stock', Colors.orange, _lowStockItems.length),
                            ..._lowStockItems.map((item) => _buildAlertCard(item)),
                          ],

                          const SizedBox(height: 80), // Space for FAB
                        ],
                      ),
                    ),
      floatingActionButton: _totalAlerts > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Creating bulk supplier order...'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_cart),
              label: Text('Order All (${_totalAlerts})'),
              backgroundColor: Colors.red,
            )
          : null,
    );
  }

  Widget _buildSummaryCard(
      String label, String count, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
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

  Widget _buildSectionHeader(String title, Color color, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.warning, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(InventoryItem item) {
    final product = _products[item.productId];
    final alertColor = _getAlertColor(item);
    final stockDeficit = item.reorderLevel - item.quantity;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: () => _showItemDetails(item),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Alert Icon
              CircleAvatar(
                backgroundColor: alertColor,
                child: Icon(
                  _getAlertIcon(item),
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ?? 'Product #${item.productId}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stock: ${item.quantity} ${item.unit} / ${item.reorderLevel} ${item.unit}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    Text(
                      'Need: ${stockDeficit.toStringAsFixed(1)} ${item.unit}',
                      style: TextStyle(
                        color: alertColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Alert Badge & Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: alertColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getAlertLabel(item),
                      style: TextStyle(
                        fontSize: 10,
                        color: alertColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => _dismissAlert(item),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Dismiss',
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: Colors.grey[400]),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
