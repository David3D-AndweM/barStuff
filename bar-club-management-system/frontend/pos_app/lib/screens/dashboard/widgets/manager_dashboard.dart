import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_card.dart';
import '../../../core/animations/page_transitions.dart';
import '../../manager/store_operations_screen.dart';
import '../../manager/staff_management_screen.dart';
import '../../manager/daily_reports_screen.dart';
import '../../manager/cashup_management_screen.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final List<Animation<double>> _itemAnimations = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Staggered animations for each card
    for (int i = 0; i < 6; i++) {
      final start = i * 0.1;
      final end = start + 0.5;
      _itemAnimations.add(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            start,
            end > 1.0 ? 1.0 : end,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    }

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildAnimatedActionCard(
                context,
                0,
                'Store Operations',
                Icons.storefront_rounded,
                AppTheme.primaryColor,
                () => context.pushSmooth(
                  const StoreOperationsScreen(),
                  transition: TransitionType.slideUp,
                ),
                'Daily operations',
              ),
              _buildAnimatedActionCard(
                context,
                1,
                'Staff',
                Icons.groups_rounded,
                AppTheme.secondaryColor,
                () => context.pushSmooth(
                  const StaffManagementScreen(),
                  transition: TransitionType.slideUp,
                ),
                'Manage staff',
              ),
              _buildAnimatedActionCard(
                context,
                2,
                'Daily Reports',
                Icons.analytics_rounded,
                const Color(0xFF7E57C2),
                () => context.pushSmooth(
                  const DailyReportsScreen(),
                  transition: TransitionType.slideUp,
                ),
                'Sales & performance',
              ),
              _buildAnimatedActionCard(
                context,
                3,
                'Cash-Ups',
                Icons.account_balance_wallet_rounded,
                AppTheme.successColor,
                () => context.pushSmooth(
                  const CashUpManagementScreen(),
                  transition: TransitionType.slideUp,
                ),
                'Till management',
              ),
              _buildAnimatedActionCard(
                context,
                4,
                'Orders',
                Icons.receipt_long_rounded,
                AppTheme.warningColor,
                () => Navigator.pushNamed(context, '/orders'),
                'View all orders',
              ),
              _buildAnimatedActionCard(
                context,
                5,
                'Products',
                Icons.inventory_2_rounded,
                AppTheme.accentColor,
                () => Navigator.pushNamed(context, '/product-management'),
                'Product catalog',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedActionCard(
    BuildContext context,
    int index,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    String description,
  ) {
    return AnimatedBuilder(
      animation: _itemAnimations[index],
      builder: (context, child) {
        return Transform.scale(
          scale: _itemAnimations[index].value,
          child: Opacity(
            opacity: _itemAnimations[index].value,
            child: child,
          ),
        );
      },
      child: DashboardActionCard(
        title: title,
        subtitle: description,
        icon: icon,
        iconColor: color,
        onTap: onTap,
      ),
    );
  }
}
