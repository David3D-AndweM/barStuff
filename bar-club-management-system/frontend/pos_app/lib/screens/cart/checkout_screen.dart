import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedOrderType = 'DINE_IN';
  String _selectedPaymentMethod = 'CASH';
  String? _selectedLocation;
  String? _selectedSection;
  bool _isProcessing = false;

  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _sectionController = TextEditingController();

  final List<Map<String, String>> _orderTypes = [
    {'value': 'DINE_IN', 'label': 'Dine In', 'icon': 'restaurant'},
    {'value': 'TAKEAWAY', 'label': 'Takeaway', 'icon': 'takeout_dining'},
    {'value': 'DELIVERY', 'label': 'Delivery', 'icon': 'delivery_dining'},
  ];

  final List<String> _locations = [
    'Main Floor',
    'Patio',
    'Bar Area',
    'VIP Section',
    'Terrace',
    'Garden',
  ];

  final List<String> _sections = [
    'Section A',
    'Section B',
    'Section C',
    'Section D',
    'Section E',
  ];

  final List<Map<String, String>> _paymentMethods = [
    {'value': 'CASH', 'label': 'Cash', 'icon': 'payments'},
    {'value': 'CARD', 'label': 'Card', 'icon': 'credit_card'},
    {'value': 'MOBILE', 'label': 'Mobile Payment', 'icon': 'phone_android'},
  ];

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'takeout_dining':
        return Icons.takeout_dining;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'payments':
        return Icons.payments;
      case 'credit_card':
        return Icons.credit_card;
      case 'phone_android':
        return Icons.phone_android;
      default:
        return Icons.help;
    }
  }

  Future<void> _processOrder() async {
    setState(() => _isProcessing = true);

    final cart = Provider.of<CartProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Check if bar/till is selected
    if (authProvider.selectedBarTill == null) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No bar/till assigned. Please contact your manager.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Create order with actual bar/till ID from user's assignment
    final order = cart.createOrder(
      bartillId: authProvider.selectedBarTill!.id!,
      waiterId: authProvider.user!.id!,
      orderType: _selectedOrderType,
      paymentMethod: _selectedPaymentMethod,
      location: _selectedLocation,
      section: _selectedSection,
    );

    final createdOrder = await orderProvider.createOrder(order);

    setState(() => _isProcessing = false);

    if (createdOrder != null && mounted) {
      cart.clear();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 12),
              Text('Order Placed!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order Number: ${createdOrder.orderNumber}'),
              const SizedBox(height: 8),
              Text('Total: \$${createdOrder.totalAmount.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              Text('Payment: $_selectedPaymentMethod'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Done'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed('/orders');
              },
              child: const Text('View Orders'),
            ),
          ],
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProvider.error ?? 'Failed to create order'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order Type',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._orderTypes.map((type) => _buildOptionCard(
                    label: type['label']!,
                    icon: _getIcon(type['icon']!),
                    value: type['value']!,
                    groupValue: _selectedOrderType,
                    onChanged: (value) {
                      setState(() => _selectedOrderType = value!);
                    },
                  )),
              const SizedBox(height: 32),
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._paymentMethods.map((method) => _buildOptionCard(
                    label: method['label']!,
                    icon: _getIcon(method['icon']!),
                    value: method['value']!,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() => _selectedPaymentMethod = value!);
                    },
                  )),
              const SizedBox(height: 32),
              if (_selectedOrderType == 'DINE_IN') ...[
                const Text(
                  'Seating Details (Optional)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildLocationDropdown(),
                const SizedBox(height: 16),
                _buildSectionDropdown(),
                const SizedBox(height: 32),
              ],
              _buildOrderSummary(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _processOrder,
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Place Order',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String label,
    required IconData icon,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value == groupValue;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
      child: RadioListTile<String>(
        title: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
            ),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(height: 24),
                _buildSummaryRow('Items', '${cart.itemCount}'),
                _buildSummaryRow('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                _buildSummaryRow('Tax', '\$${cart.taxAmount.toStringAsFixed(2)}'),
                const Divider(height: 24),
                _buildSummaryRow(
                  'Total',
                  '\$${cart.total.toStringAsFixed(2)}',
                  isTotal: true,
                ),
              ],
            ),
          ),
        );
      },
    );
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
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedLocation,
      decoration: InputDecoration(
        labelText: 'Location',
        hintText: 'Select location',
        prefixIcon: const Icon(Icons.place),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: _locations.map((location) {
        return DropdownMenuItem<String>(
          value: location,
          child: Text(location),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedLocation = value;
        });
      },
    );
  }

  Widget _buildSectionDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSection,
      decoration: InputDecoration(
        labelText: 'Section',
        hintText: 'Select section',
        prefixIcon: const Icon(Icons.table_bar),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: _sections.map((section) {
        return DropdownMenuItem<String>(
          value: section,
          child: Text(section),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSection = value;
        });
      },
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    _sectionController.dispose();
    super.dispose();
  }
}
