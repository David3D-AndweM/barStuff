import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/inventory_provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  bool _showLowStockOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventoryProvider>(context, listen: false).loadInventory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          FilterChip(
            label: const Text('Low Stock'),
            selected: _showLowStockOnly,
            onSelected: (selected) {
              setState(() => _showLowStockOnly = selected);
              Provider.of<InventoryProvider>(context, listen: false)
                  .loadInventory(lowStockOnly: selected);
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(provider.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadInventory(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final items = _showLowStockOnly ? provider.lowStockItems : provider.items;

          if (items.isEmpty) {
            return const Center(child: Text('No inventory items found'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadInventory(lowStockOnly: _showLowStockOnly),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final stockPercentage =
                    (item.currentStock / item.maximumStock * 100).clamp(0, 100);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: item.isLowStock
                          ? AppTheme.errorColor
                          : AppTheme.secondaryColor,
                      child: Icon(
                        item.isLowStock ? Icons.warning : Icons.inventory_2,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      item.productName ?? 'Product #${item.productId}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('${item.storeName} ${item.barTillName != null ? "• ${item.barTillName}" : ""}'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: stockPercentage / 100,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  item.isLowStock
                                      ? AppTheme.errorColor
                                      : AppTheme.secondaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${item.currentStock.toInt()}/${item.maximumStock.toInt()}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
