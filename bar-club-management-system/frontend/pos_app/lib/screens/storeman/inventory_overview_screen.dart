import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/inventory_service.dart';
import '../../services/api/product_service.dart';
import '../../models/inventory.dart';
import '../../models/product.dart';

class InventoryOverviewScreen extends StatefulWidget {
  const InventoryOverviewScreen({super.key});

  @override
  State<InventoryOverviewScreen> createState() => _InventoryOverviewScreenState();
}

class _InventoryOverviewScreenState extends State<InventoryOverviewScreen> {
  final InventoryService _inventoryService = InventoryService();
  final ProductService _productService = ProductService();

  List<InventoryItem> _inventory = [];
  Map<int, Product> _products = {};

  bool _isLoading = false;
  String? _error;

  int _totalItems = 0;
  int _lowStockCount = 0;
  int _outOfStockCount = 0;
  double _totalValue = 0;

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  Future<void> _loadInventory() async {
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

      // Calculate metrics
      int total = inventory.length;
      int lowStock = 0;
      int outOfStock = 0;
      double value = 0;

      for (var item in inventory) {
        if (item.quantity == 0) {
          outOfStock++;
        } else if (item.quantity <= item.reorderLevel) {
          lowStock++;
        }

        final product = productMap[item.productId];
        if (product != null) {
          value += item.quantity * product.price;
        }
      }

      setState(() {
        _inventory = inventory;
        _products = productMap;
        _totalItems = total;
        _lowStockCount = lowStock;
        _outOfStockCount = outOfStock;
        _totalValue = value;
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

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getStockIcon(item),
              color: _getStockColor(item),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(product?.name ?? 'Product #${item.productId}'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Current Stock', '${item.quantity} ${item.unit}'),
              _buildDetailRow('Reorder Level', '${item.reorderLevel} ${item.unit}'),
              if (product != null) ...[
                _buildDetailRow('Price', '\$${product.price.toStringAsFixed(2)}'),
                _buildDetailRow('Category', product.category),
                _buildDetailRow(
                  'Stock Value',
                  '\$${(item.quantity * product.price).toStringAsFixed(2)}',
                ),
              ],
              const Divider(height: 24),
              _buildDetailRow(
                'Status',
                item.quantity == 0
                    ? 'Out of Stock'
                    : item.quantity <= item.reorderLevel
                        ? 'Low Stock'
                        : 'In Stock',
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Color _getStockColor(InventoryItem item) {
    if (item.quantity == 0) return Colors.red;
    if (item.quantity <= item.reorderLevel) return Colors.orange;
    return Colors.green;
  }

  IconData _getStockIcon(InventoryItem item) {
    if (item.quantity == 0) return Icons.remove_circle;
    if (item.quantity <= item.reorderLevel) return Icons.warning;
    return Icons.check_circle;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInventory,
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
                        onPressed: _loadInventory,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Summary Cards
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricCard(
                                  'Total Items',
                                  '$_totalItems',
                                  Icons.inventory,
                                  Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetricCard(
                                  'Total Value',
                                  '\$${_totalValue.toStringAsFixed(0)}',
                                  Icons.attach_money,
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricCard(
                                  'Low Stock',
                                  '$_lowStockCount',
                                  Icons.warning,
                                  Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMetricCard(
                                  'Out of Stock',
                                  '$_outOfStockCount',
                                  Icons.remove_circle,
                                  Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Inventory List
                    Expanded(
                      child: _inventory.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inventory_2,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No inventory items found',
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
                              itemCount: _inventory.length,
                              itemBuilder: (context, index) {
                                final item = _inventory[index];
                                final product = _products[item.productId];
                                final stockValue = product != null
                                    ? item.quantity * product.price
                                    : 0.0;

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: _getStockColor(item),
                                      child: Icon(
                                        _getStockIcon(item),
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      product?.name ?? 'Product #${item.productId}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Stock: ${item.quantity} ${item.unit}',
                                        ),
                                        if (item.quantity <= item.reorderLevel)
                                          Text(
                                            'Reorder at: ${item.reorderLevel} ${item.unit}',
                                            style: TextStyle(
                                              color: Colors.orange[700],
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        if (product != null)
                                          Text(
                                            '\$${stockValue.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getStockColor(item).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            item.quantity == 0
                                                ? 'OUT'
                                                : item.quantity <= item.reorderLevel
                                                    ? 'LOW'
                                                    : 'OK',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: _getStockColor(item),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _showItemDetails(item),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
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
