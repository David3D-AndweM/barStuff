import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_base.dart';
import '../../../core/animations/page_transitions.dart';
import '../../owner/stores_screen.dart';
import '../../owner/users_screen.dart';
import '../../owner/reports_screen.dart';
import '../../owner/settings_screen.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedDashboardGrid(
      actions: [
        DashboardAction(
          title: 'Stores',
          subtitle: 'Manage stores',
          icon: Icons.storefront_rounded,
          iconColor: AppTheme.primaryColor,
          onTap: () => context.pushSmooth(
            const StoresScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Users',
          subtitle: 'Staff & permissions',
          icon: Icons.groups_rounded,
          iconColor: AppTheme.secondaryColor,
          onTap: () => context.pushSmooth(
            const UsersScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Products',
          subtitle: 'Product catalog',
          icon: Icons.inventory_2_rounded,
          iconColor: AppTheme.accentColor,
          onTap: () => Navigator.pushNamed(context, '/product-management'),
        ),
        DashboardAction(
          title: 'Orders',
          subtitle: 'View all orders',
          icon: Icons.receipt_long_rounded,
          iconColor: AppTheme.successColor,
          onTap: () => Navigator.pushNamed(context, '/orders'),
        ),
        DashboardAction(
          title: 'Reports',
          subtitle: 'Sales & performance',
          icon: Icons.analytics_rounded,
          iconColor: const Color(0xFF7E57C2),
          onTap: () => context.pushSmooth(
            const ReportsScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Settings',
          subtitle: 'System settings',
          icon: Icons.settings_rounded,
          iconColor: Colors.grey,
          onTap: () => context.pushSmooth(
            const SettingsScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
      ],
    );
  }
}
