import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_base.dart';
import '../../../core/animations/page_transitions.dart';
import '../../waiter/my_orders_screen.dart';
import '../../waiter/tables_screen.dart';

class WaiterDashboard extends StatelessWidget {
  const WaiterDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedDashboardGrid(
      actions: [
        DashboardAction(
          title: 'New Order',
          subtitle: 'Create order',
          icon: Icons.add_shopping_cart_rounded,
          iconColor: AppTheme.primaryColor,
          onTap: () => Navigator.pushNamed(context, '/products'),
        ),
        DashboardAction(
          title: 'My Orders',
          subtitle: 'Manage orders',
          icon: Icons.receipt_long_rounded,
          iconColor: AppTheme.secondaryColor,
          onTap: () => context.pushSmooth(
            const MyOrdersScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Tables',
          subtitle: 'Table assignments',
          icon: Icons.table_restaurant_rounded,
          iconColor: AppTheme.warningColor,
          onTap: () => context.pushSmooth(
            const TablesScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Menu',
          subtitle: 'Browse items',
          icon: Icons.restaurant_menu_rounded,
          iconColor: AppTheme.accentColor,
          onTap: () => Navigator.pushNamed(context, '/products'),
        ),
      ],
    );
  }
}
