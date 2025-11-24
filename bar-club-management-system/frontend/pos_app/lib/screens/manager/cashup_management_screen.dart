import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api/finance_service.dart';
import '../../services/api/store_service.dart';
import '../../models/finance.dart';
import '../../models/store.dart';

class CashUpManagementScreen extends StatefulWidget {
  const CashUpManagementScreen({super.key});

  @override
  State<CashUpManagementScreen> createState() => _CashUpManagementScreenState();
}

class _CashUpManagementScreenState extends State<CashUpManagementScreen> {
  final FinanceService _financeService = FinanceService();
  final StoreService _storeService = StoreService();

  List<CashUp> _cashUps = [];
  List<BarTill> _barTills = [];

  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load cash-ups
      final cashUpsResult = await _financeService.getCashUps();
      final allCashUps = ((cashUpsResult['results'] ?? []) as List)
          .map((json) => CashUp.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter by selected date
      final filteredCashUps = allCashUps.where((cashUp) {
        final cashUpDate = cashUp.createdAt;
        return cashUpDate?.year == _selectedDate.year &&
            cashUpDate?.month == _selectedDate.month &&
            cashUpDate?.day == _selectedDate.day;
      }).toList();

      // Load all bar/tills
      final tillsResult = await _storeService.getAllBarTills();
      final barTills = ((tillsResult['results'] ?? []) as List)
          .map((json) => BarTill.fromJson(json as Map<String, dynamic>))
          .toList();

      setState(() {
        _cashUps = filteredCashUps;
        _barTills = barTills;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _loadData();
    }
  }

  void _showCreateCashUp() {
    final expectedAmountController = TextEditingController();
    final actualAmountController = TextEditingController();
    final notesController = TextEditingController();
    int? selectedTillId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Cash-Up'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: selectedTillId,
                  decoration: const InputDecoration(
                    labelText: 'Bar/Till',
                    border: OutlineInputBorder(),
                  ),
                  items: _barTills.map((till) {
                    return DropdownMenuItem(
                      value: till.id,
                      child: Text(till.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedTillId = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: expectedAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Expected Amount',
                    border: OutlineInputBorder(),
                    prefixText: '\$',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: actualAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Actual Amount',
                    border: OutlineInputBorder(),
                    prefixText: '\$',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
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
                if (selectedTillId == null ||
                    expectedAmountController.text.isEmpty ||
                    actualAmountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all required fields'),
                    ),
                  );
                  return;
                }

                try {
                  final expected = double.parse(expectedAmountController.text);
                  final actual = double.parse(actualAmountController.text);
                  final variance = actual - expected;

                  await _financeService.createCashUp({
                    'bar_till': selectedTillId,
                    'expected_amount': expected.toStringAsFixed(2),
                    'actual_amount': actual.toStringAsFixed(2),
                    'variance': variance.toStringAsFixed(2),
                    'notes': notesController.text,
                    'status': 'verified',
                  });

                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cash-up created successfully'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCashUpDetails(CashUp cashUp) {
    final till = _barTills.firstWhere(
      (t) => t.id == cashUp.barTillId,
      orElse: () => BarTill(
        id: cashUp.barTillId,
        name: 'Unknown Till',
        storeId: 0,
        type: 'TILL',
        isActive: false,
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.account_balance_wallet,
              color: cashUp.variance >= 0 ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 8),
            const Text('Cash-Up Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Bar/Till', till.name),
              _buildDetailRow('Status', cashUp.status.toUpperCase()),
              _buildDetailRow(
                'Date',
                DateFormat('MMM d, y HH:mm').format(cashUp.createdAt ?? DateTime.now()),
              ),
              const Divider(height: 24),
              _buildDetailRow(
                'Expected',
                '\$${cashUp.expectedAmount.toStringAsFixed(2)}',
              ),
              _buildDetailRow(
                'Actual',
                '\$${cashUp.actualAmount.toStringAsFixed(2)}',
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Variance:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    cashUp.variance >= 0
                        ? '+\$${cashUp.variance.toStringAsFixed(2)}'
                        : '-\$${(-cashUp.variance).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: cashUp.variance >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              if (cashUp.notes != null && cashUp.notes!.isNotEmpty) ...[
                const Divider(height: 24),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(cashUp.notes!),
              ],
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

  @override
  Widget build(BuildContext context) {
    // Calculate summary stats
    final totalExpected = _cashUps.fold<double>(
      0,
      (sum, cu) => sum + cu.expectedAmount,
    );
    final totalActual = _cashUps.fold<double>(
      0,
      (sum, cu) => sum + cu.actualAmount,
    );
    final totalVariance = _cashUps.fold<double>(
      0,
      (sum, cu) => sum + cu.variance,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash-Up Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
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
              : Column(
                  children: [
                    // Date Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('EEEE, MMMM d, y').format(_selectedDate),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _selectDate,
                            icon: const Icon(Icons.edit),
                            label: const Text('Change'),
                          ),
                        ],
                      ),
                    ),

                    // Summary Cards
                    if (_cashUps.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Card(
                                color: Colors.blue[50],
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      const Text('Expected'),
                                      Text(
                                        '\$${totalExpected.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Card(
                                color: Colors.green[50],
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      const Text('Actual'),
                                      Text(
                                        '\$${totalActual.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Card(
                                color: totalVariance >= 0
                                    ? Colors.green[50]
                                    : Colors.red[50],
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      const Text('Variance'),
                                      Text(
                                        totalVariance >= 0
                                            ? '+\$${totalVariance.toStringAsFixed(2)}'
                                            : '-\$${(-totalVariance).toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: totalVariance >= 0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Cash-Ups List
                    Expanded(
                      child: _cashUps.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No cash-ups for this date',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _showCreateCashUp,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Create Cash-Up'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _cashUps.length,
                              itemBuilder: (context, index) {
                                final cashUp = _cashUps[index];
                                final till = _barTills.firstWhere(
                                  (t) => t.id == cashUp.barTillId,
                                  orElse: () => BarTill(
                                    id: cashUp.barTillId,
                                    name: 'Unknown Till',
                                    storeId: 0,
                                    type: 'TILL',
                                    isActive: false,
                                  ),
                                );

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: cashUp.variance >= 0
                                          ? Colors.green
                                          : Colors.red,
                                      child: Icon(
                                        cashUp.variance >= 0
                                            ? Icons.trending_up
                                            : Icons.trending_down,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      till.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Expected: \$${cashUp.expectedAmount.toStringAsFixed(2)} • Actual: \$${cashUp.actualAmount.toStringAsFixed(2)}',
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          cashUp.variance >= 0
                                              ? '+\$${cashUp.variance.toStringAsFixed(2)}'
                                              : '-\$${(-cashUp.variance).toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: cashUp.variance >= 0
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                        Text(
                                          cashUp.status.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _showCashUpDetails(cashUp),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCashUp,
        child: const Icon(Icons.add),
      ),
    );
  }
}
