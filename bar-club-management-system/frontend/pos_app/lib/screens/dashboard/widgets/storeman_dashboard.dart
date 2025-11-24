import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_base.dart';
import '../../../core/animations/page_transitions.dart';
import '../../storeman/inventory_overview_screen.dart';
import '../../storeman/stock_management_screen.dart';
import '../../storeman/supplier_orders_screen.dart';
import '../../storeman/stock_alerts_screen.dart';

class StoremanDashboard extends StatelessWidget {
  const StoremanDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedDashboardGrid(
      actions: [
        DashboardAction(
          title: 'Inventory Overview',
          subtitle: 'Stock levels',
          icon: Icons.warehouse_rounded,
          iconColor: AppTheme.primaryColor,
          onTap: () => context.pushSmooth(
            const InventoryOverviewScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Stock Management',
          subtitle: 'Adjust inventory',
          icon: Icons.edit_note_rounded,
          iconColor: AppTheme.secondaryColor,
          onTap: () => context.pushSmooth(
            const StockManagementScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Supplier Orders',
          subtitle: 'Manage orders',
          icon: Icons.shopping_cart_rounded,
          iconColor: AppTheme.accentColor,
          onTap: () => context.pushSmooth(
            const SupplierOrdersScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Stock Alerts',
          subtitle: 'Low stock items',
          icon: Icons.warning_amber_rounded,
          iconColor: AppTheme.errorColor,
          onTap: () => context.pushSmooth(
            const StockAlertsScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Products',
          subtitle: 'View catalog',
          icon: Icons.inventory_2_rounded,
          iconColor: AppTheme.warningColor,
          onTap: () => Navigator.pushNamed(context, '/products'),
        ),
        DashboardAction(
          title: 'Orders',
          subtitle: 'View history',
          icon: Icons.receipt_rounded,
          iconColor: const Color(0xFF7E57C2),
          onTap: () => Navigator.pushNamed(context, '/orders'),
        ),
      ],
    );
  }
}
