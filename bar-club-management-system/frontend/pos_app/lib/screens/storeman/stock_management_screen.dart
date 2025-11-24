import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/inventory_service.dart';
import '../../services/api/product_service.dart';
import '../../models/inventory.dart';
import '../../models/product.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  final InventoryService _inventoryService = InventoryService();
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();

  List<InventoryItem> _inventory = [];
  Map<int, Product> _products = {};
  List<InventoryItem> _filteredInventory = [];

  bool _isLoading = false;
  String? _error;
  String _filterStatus = 'all'; // all, low, out

  @override
  void initState() {
    super.initState();
    _loadInventory();
    _searchController.addListener(_filterInventory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

      setState(() {
        _inventory = inventory;
        _products = productMap;
        _filteredInventory = inventory;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterInventory() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredInventory = _inventory.where((item) {
        final product = _products[item.productId];
        final matchesSearch = product != null &&
            (product.name.toLowerCase().contains(query) ||
                product.category.toLowerCase().contains(query));

        final matchesStatus = _filterStatus == 'all' ||
            (_filterStatus == 'out' && item.quantity == 0) ||
            (_filterStatus == 'low' &&
                item.quantity > 0 &&
                item.quantity <= item.reorderLevel);

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  void _showStockAdjustmentDialog(InventoryItem item) {
    final product = _products[item.productId];
    String adjustmentType = 'add'; // add, remove, set
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(Icons.inventory_2, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Adjust Stock',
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
                  // Product Info
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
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
                            'Current Stock: ${item.quantity} ${item.unit}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Adjustment Type
                  const Text(
                    'Adjustment Type',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'add',
                        label: Text('Add'),
                        icon: Icon(Icons.add),
                      ),
                      ButtonSegment(
                        value: 'remove',
                        label: Text('Remove'),
                        icon: Icon(Icons.remove),
                      ),
                      ButtonSegment(
                        value: 'set',
                        label: Text('Set'),
                        icon: Icon(Icons.edit),
                      ),
                    ],
                    selected: {adjustmentType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        adjustmentType = newSelection.first;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Quantity Input
                  TextField(
                    controller: quantityController,
                    decoration: InputDecoration(
                      labelText: adjustmentType == 'set'
                          ? 'New Quantity'
                          : 'Quantity to ${adjustmentType == 'add' ? 'Add' : 'Remove'}',
                      border: const OutlineInputBorder(),
                      suffixText: item.unit,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // Reason
                  TextField(
                    controller: reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Reason (Optional)',
                      border: OutlineInputBorder(),
                      hintText: 'e.g., Stock delivery, Breakage, Correction',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // Preview
                  if (quantityController.text.isNotEmpty)
                    Card(
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'New Stock Level:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _calculateNewQuantity(
                                    item.quantity,
                                    adjustmentType,
                                    double.tryParse(quantityController.text) ??
                                        0,
                                  ).toString() +
                                  ' ${item.unit}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final quantity =
                      double.tryParse(quantityController.text) ?? 0;
                  if (quantity <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please enter a valid quantity')),
                    );
                    return;
                  }

                  final newQuantity = _calculateNewQuantity(
                    item.quantity,
                    adjustmentType,
                    quantity,
                  );

                  if (newQuantity < 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Cannot reduce stock below zero')),
                    );
                    return;
                  }

                  try {
                    await _inventoryService.updateInventory(
                      item.id!,
                      {'quantity': newQuantity.toString()},
                    );

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Stock updated successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _loadInventory();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update stock: $e')),
                    );
                  }
                },
                child: const Text('Update Stock'),
              ),
            ],
          );
        },
      ),
    );
  }

  double _calculateNewQuantity(
      double currentQty, String type, double adjustQty) {
    switch (type) {
      case 'add':
        return currentQty + adjustQty;
      case 'remove':
        return currentQty - adjustQty;
      case 'set':
        return adjustQty;
      default:
        return currentQty;
    }
  }

  void _showReorderLevelDialog(InventoryItem item) {
    final product = _products[item.productId];
    final reorderController =
        TextEditingController(text: item.reorderLevel.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Reorder Level'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product?.name ?? 'Product #${item.productId}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Current Reorder Level: ${item.reorderLevel} ${item.unit}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reorderController,
              decoration: InputDecoration(
                labelText: 'New Reorder Level',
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
            onPressed: () async {
              final newLevel = double.tryParse(reorderController.text) ?? 0;
              if (newLevel <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please enter a valid reorder level')),
                );
                return;
              }

              try {
                await _inventoryService.updateInventory(
                  item.id!,
                  {'reorder_level': newLevel.toString()},
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reorder level updated successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadInventory();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Failed to update reorder level: $e')),
                );
              }
            },
            child: const Text('Update'),
          ),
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
        title: const Text('Stock Management'),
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
                    // Search and Filter
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search products...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'all',
                                label: Text('All'),
                                icon: Icon(Icons.inventory),
                              ),
                              ButtonSegment(
                                value: 'low',
                                label: Text('Low Stock'),
                                icon: Icon(Icons.warning),
                              ),
                              ButtonSegment(
                                value: 'out',
                                label: Text('Out of Stock'),
                                icon: Icon(Icons.remove_circle),
                              ),
                            ],
                            selected: {_filterStatus},
                            onSelectionChanged: (Set<String> newSelection) {
                              setState(() {
                                _filterStatus = newSelection.first;
                                _filterInventory();
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    // Results Count
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_filteredInventory.length} items',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (_searchController.text.isNotEmpty ||
                              _filterStatus != 'all')
                            TextButton.icon(
                              icon: const Icon(Icons.clear, size: 16),
                              label: const Text('Clear Filters'),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _filterStatus = 'all';
                                  _filterInventory();
                                });
                              },
                            ),
                        ],
                      ),
                    ),

                    // Inventory List
                    Expanded(
                      child: _filteredInventory.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No items found',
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
                              itemCount: _filteredInventory.length,
                              itemBuilder: (context, index) {
                                final item = _filteredInventory[index];
                                final product = _products[item.productId];

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor:
                                                  _getStockColor(item),
                                              child: Icon(
                                                _getStockIcon(item),
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product?.name ??
                                                        'Product #${item.productId}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  if (product != null)
                                                    Text(
                                                      product.category,
                                                      style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  '${item.quantity} ${item.unit}',
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: _getStockColor(item),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _getStockColor(item)
                                                        .withOpacity(0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  child: Text(
                                                    item.quantity == 0
                                                        ? 'OUT'
                                                        : item.quantity <=
                                                                item
                                                                    .reorderLevel
                                                            ? 'LOW'
                                                            : 'OK',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color:
                                                          _getStockColor(item),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(Icons.notifications,
                                                size: 16,
                                                color: Colors.grey[600]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Reorder at: ${item.reorderLevel} ${item.unit}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                icon: const Icon(
                                                    Icons.edit_notifications,
                                                    size: 18),
                                                label: const Text('Reorder'),
                                                onPressed: () =>
                                                    _showReorderLevelDialog(
                                                        item),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                icon: const Icon(Icons.edit,
                                                    size: 18),
                                                label: const Text('Adjust'),
                                                onPressed: () =>
                                                    _showStockAdjustmentDialog(
                                                        item),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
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
}
