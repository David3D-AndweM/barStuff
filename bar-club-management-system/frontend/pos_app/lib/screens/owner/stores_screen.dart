import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/store_service.dart';
import '../../models/store.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  final StoreService _storeService = StoreService();
  List<Store> _stores = [];
  List<BarTill> _barTills = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  Future<void> _loadStores() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _storeService.getStores();
      setState(() {
        _stores = ((result['results'] ?? []) as List)
            .map((json) => Store.fromJson(json as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadBarTills(int storeId) async {
    try {
      final result = await _storeService.getBarTills(storeId: storeId);
      setState(() {
        _barTills = ((result['results'] ?? []) as List)
            .map((json) => BarTill.fromJson(json as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bars/tills: $e')),
      );
    }
  }

  void _showStoreDialog({Store? store}) {
    final nameController = TextEditingController(text: store?.name ?? '');
    final addressController = TextEditingController(text: store?.address ?? '');
    final phoneController = TextEditingController(text: store?.phone ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(store == null ? 'Add New Store' : 'Edit Store'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Store Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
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
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Store name is required')),
                );
                return;
              }

              try {
                if (store == null) {
                  await _storeService.createStore({
                    'name': nameController.text,
                    'address': addressController.text,
                    'phone': phoneController.text,
                    'is_active': true,
                  });
                } else {
                  await _storeService.updateStore(store.id!, {
                    'name': nameController.text,
                    'address': addressController.text,
                    'phone': phoneController.text,
                  });
                }

                Navigator.pop(context);
                _loadStores();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(store == null
                        ? 'Store created successfully'
                        : 'Store updated successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text(store == null ? 'Create' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _showBarTillDialog(int storeId, {BarTill? barTill}) {
    final nameController = TextEditingController(text: barTill?.name ?? '');
    final locationController = TextEditingController(text: '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(barTill == null ? 'Add New Bar/Till' : 'Edit Bar/Till'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Bar/Till Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(),
              ),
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
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bar/Till name is required')),
                );
                return;
              }

              try {
                if (barTill == null) {
                  await _storeService.createBarTill({
                    'name': nameController.text,
                    'store': storeId,
                    'location': locationController.text,
                    'type': 'BAR',
                    'is_active': true,
                  });
                } else {
                  await _storeService.updateBarTill(barTill.id!, {
                    'name': nameController.text,
                    'location': locationController.text,
                  });
                }

                Navigator.pop(context);
                _loadBarTills(storeId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(barTill == null
                        ? 'Bar/Till created successfully'
                        : 'Bar/Till updated successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text(barTill == null ? 'Create' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _showStoreDetails(Store store) async {
    await _loadBarTills(store.id!);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(store.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Address', store.address ?? 'Not set'),
              _buildInfoRow('Phone', store.phone ?? 'Not set'),
              _buildInfoRow(
                'Status',
                store.isActive ? 'Active' : 'Inactive',
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bars/Tills',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      Navigator.pop(context);
                      _showBarTillDialog(store.id!);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._barTills.map((barTill) => Card(
                    child: ListTile(
                      title: Text(barTill.name),
                      subtitle: Text(
                        barTill.isActive ? 'Active' : 'Inactive',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.pop(context);
                          _showBarTillDialog(store.id!, barTill: barTill);
                        },
                      ),
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showStoreDialog(store: store);
            },
            child: const Text('Edit Store'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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
        title: const Text('Stores Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStores,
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
                        onPressed: _loadStores,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _stores.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('No stores found'),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _showStoreDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Store'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _stores.length,
                      itemBuilder: (context, index) {
                        final store = _stores[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: store.isActive
                                  ? AppTheme.primaryColor
                                  : Colors.grey,
                              child: const Icon(Icons.store, color: Colors.white),
                            ),
                            title: Text(
                              store.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(store.address ?? 'No address'),
                            trailing: Icon(
                              store.isActive
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: store.isActive ? Colors.green : Colors.red,
                            ),
                            onTap: () => _showStoreDetails(store),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStoreDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
