import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashboard_base.dart';
import '../../../core/animations/page_transitions.dart';
import '../../cashier/payment_processing_screen.dart';
import '../../cashier/till_management_screen.dart';
import '../../cashier/order_queue_screen.dart';
import '../../cashier/end_of_day_screen.dart';

class CashierDashboard extends StatelessWidget {
  const CashierDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedDashboardGrid(
      actions: [
        DashboardAction(
          title: 'Process Payment',
          subtitle: 'Accept payments',
          icon: Icons.payment_rounded,
          iconColor: AppTheme.primaryColor,
          onTap: () => context.pushSmooth(
            const PaymentProcessingScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Till Management',
          subtitle: 'Open/Close till',
          icon: Icons.point_of_sale_rounded,
          iconColor: AppTheme.secondaryColor,
          onTap: () => context.pushSmooth(
            const TillManagementScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'Order Queue',
          subtitle: 'Pending orders',
          icon: Icons.queue_rounded,
          iconColor: const Color(0xFF1E88E5),
          onTap: () => context.pushSmooth(
            const OrderQueueScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'End of Day',
          subtitle: 'Daily summary',
          icon: Icons.event_available_rounded,
          iconColor: AppTheme.successColor,
          onTap: () => context.pushSmooth(
            const EndOfDayScreen(),
            transition: TransitionType.slideUp,
          ),
        ),
        DashboardAction(
          title: 'All Orders',
          subtitle: 'View all orders',
          icon: Icons.receipt_long_rounded,
          iconColor: AppTheme.warningColor,
          onTap: () => Navigator.pushNamed(context, '/orders'),
        ),
        DashboardAction(
          title: 'Products',
          subtitle: 'View catalog',
          icon: Icons.inventory_2_rounded,
          iconColor: AppTheme.accentColor,
          onTap: () => Navigator.pushNamed(context, '/products'),
        ),
      ],
    );
  }
}
