import 'package:flutter/material.dart';
import 'animated_card.dart';
import '../animations/page_transitions.dart';

/// Base class for dashboard action items
class DashboardAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const DashboardAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });
}

/// Reusable animated dashboard grid
class AnimatedDashboardGrid extends StatefulWidget {
  final List<DashboardAction> actions;
  final int crossAxisCount;
  final String title;

  const AnimatedDashboardGrid({
    super.key,
    required this.actions,
    this.crossAxisCount = 2,
    this.title = 'Quick Actions',
  });

  @override
  State<AnimatedDashboardGrid> createState() => _AnimatedDashboardGridState();
}

class _AnimatedDashboardGridState extends State<AnimatedDashboardGrid>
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
    for (int i = 0; i < widget.actions.length; i++) {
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.actions.length,
          itemBuilder: (context, index) {
            final action = widget.actions[index];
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
                title: action.title,
                subtitle: action.subtitle,
                icon: action.icon,
                iconColor: action.iconColor,
                onTap: action.onTap,
              ),
            );
          },
        ),
      ],
    );
  }
}
