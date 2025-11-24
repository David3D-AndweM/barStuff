# Quick Start Guide - Smooth Animations & Material 3

## Getting Started in 5 Minutes

### 1. Navigate with Smooth Transitions

Replace your old navigation:
```dart
// OLD WAY ❌
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const NextScreen()),
);

// NEW WAY ✅
context.pushSmooth(const NextScreen());

// With custom transition ✅
context.pushSmooth(
  const NextScreen(),
  transition: TransitionType.slideUp,
);
```

---

### 2. Show Smooth Snackbars

Replace your old snackbars:
```dart
// OLD WAY ❌
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Success')),
);

// NEW WAY ✅
context.showSuccessSnackbar('Order placed successfully!');
context.showErrorSnackbar('Failed to save order');
context.showInfoSnackbar('New update available');
context.showWarningSnackbar('Low stock alert');
```

---

### 3. Use Loading Skeletons

Replace spinners with skeletons:
```dart
// OLD WAY ❌
if (isLoading) {
  return const Center(child: CircularProgressIndicator());
}

// NEW WAY ✅
if (isLoading) {
  return const GridSkeleton(itemCount: 6);
}

// For lists ✅
if (isLoading) {
  return ListView.builder(
    itemCount: 5,
    itemBuilder: (_, __) => const ListItemSkeleton(),
  );
}
```

---

### 4. Create Animated Cards

Replace static cards:
```dart
// OLD WAY ❌
Card(
  child: InkWell(
    onTap: () {},
    child: Padding(
      padding: EdgeInsets.all(16),
      child: content,
    ),
  ),
)

// NEW WAY ✅
AnimatedCard(
  onTap: () {},
  child: content,
)

// Dashboard action card ✅
DashboardActionCard(
  title: 'Orders',
  subtitle: 'View all orders',
  icon: Icons.receipt_rounded,
  iconColor: Colors.blue,
  onTap: () => handleTap(),
)
```

---

### 5. Add Stats Cards

```dart
StatsCard(
  title: 'Total Sales',
  value: '\$12,450',
  icon: Icons.attach_money_rounded,
  iconColor: Colors.green,
  subtitle: '+12% from last month',
  onTap: () => viewDetails(),
)
```

---

### 6. Build Animated Dashboards

```dart
class MyDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedDashboardGrid(
      title: 'Quick Actions',
      actions: [
        DashboardAction(
          title: 'Orders',
          subtitle: 'View orders',
          icon: Icons.receipt_rounded,
          iconColor: AppTheme.primaryColor,
          onTap: () => Navigator.pushNamed(context, '/orders'),
        ),
        DashboardAction(
          title: 'Products',
          subtitle: 'Manage products',
          icon: Icons.inventory_2_rounded,
          iconColor: AppTheme.secondaryColor,
          onTap: () => Navigator.pushNamed(context, '/products'),
        ),
        // Add more actions...
      ],
    );
  }
}
```

---

## Common Patterns

### Pattern 1: Animated List

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return AnimatedCard(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () => handleItemTap(items[index]),
      child: ListTile(
        leading: Icon(items[index].icon),
        title: Text(items[index].title),
        subtitle: Text(items[index].subtitle),
        trailing: Icon(Icons.chevron_right),
      ),
    );
  },
)
```

---

### Pattern 2: Animated Grid

```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
  ),
  itemCount: items.length,
  itemBuilder: (context, index) {
    return DashboardActionCard(
      title: items[index].title,
      subtitle: items[index].subtitle,
      icon: items[index].icon,
      iconColor: items[index].color,
      onTap: () => handleTap(items[index]),
    );
  },
)
```

---

### Pattern 3: Pull to Refresh with Skeleton

```dart
RefreshIndicator(
  onRefresh: () async {
    await fetchData();
  },
  child: isLoading
      ? const GridSkeleton(itemCount: 6)
      : GridView.builder(
          // Your grid items
        ),
)
```

---

### Pattern 4: Button with Loading State

```dart
SmoothButton(
  label: 'Submit Order',
  icon: Icons.check_rounded,
  isLoading: isProcessing,
  onPressed: isProcessing ? null : () => submitOrder(),
)
```

---

## Transition Types Guide

### When to Use Each Transition

```dart
// 1. FADE SCALE (default) - General purpose
// Use for: Dashboard, main sections
context.pushSmooth(
  const DashboardScreen(),
  transition: TransitionType.fadeScale,
);

// 2. SLIDE UP - Modal-like screens
// Use for: Forms, details, overlays
context.pushSmooth(
  const AddProductScreen(),
  transition: TransitionType.slideUp,
);

// 3. SLIDE RIGHT - Hierarchical navigation
// Use for: Sub-sections, drill-down
context.pushSmooth(
  const ProductDetailsScreen(),
  transition: TransitionType.slideRight,
);

// 4. FADE - Minimal distraction
// Use for: Login, splash, full-screen changes
context.pushSmooth(
  const LoginScreen(),
  transition: TransitionType.fade,
);

// 5. SHARED AXIS - Related content
// Use for: Tabs, similar pages, carousels
context.pushSmooth(
  const OrdersScreen(),
  transition: TransitionType.sharedAxis,
);
```

---

## Pro Tips

### 1. Always Dispose Animation Controllers
```dart
@override
void dispose() {
  _animationController.dispose();
  super.dispose();
}
```

### 2. Use const Constructors
```dart
// ✅ Good - const when possible
const AnimatedCard(
  child: Text('Hello'),
)

// ❌ Avoid - unnecessary rebuilds
AnimatedCard(
  child: Text('Hello'),
)
```

### 3. Hero Animations
```dart
// Wrap matching widgets in Hero
Hero(
  tag: 'product-${product.id}',
  child: Image.network(product.imageUrl),
)
```

### 4. Stagger Grid Animations
Already built into `AnimatedDashboardGrid`! Just use it:
```dart
AnimatedDashboardGrid(
  actions: myActions,
  // Automatically staggers with 100ms delay
)
```

---

## Common Customizations

### Custom Card Colors
```dart
AnimatedCard(
  color: Colors.blue.shade50,
  child: content,
)
```

### Custom Elevation
```dart
AnimatedCard(
  elevation: 4,
  hoverElevation: 8,
  child: content,
)
```

### Disable Hover Effect
```dart
AnimatedCard(
  enableHoverEffect: false,
  child: content,
)
```

### Custom Border Radius
```dart
AnimatedCard(
  borderRadius: BorderRadius.circular(24),
  child: content,
)
```

---

## Testing Animations

### Slow Down Animations for Testing
```dart
// In main.dart for testing
timeDilation = 2.0; // 2x slower
```

### Disable Animations for Testing
```dart
// In test files
TestWidgetsFlutterBinding.ensureInitialized();
WidgetsBinding.instance.setSemanticsEnabled(false);
```

---

## Performance Tips

### 1. Use RepaintBoundary for Complex Widgets
```dart
RepaintBoundary(
  child: AnimatedCard(
    child: ComplexWidget(),
  ),
)
```

### 2. Limit Simultaneous Animations
- Stagger animations (built-in!)
- Don't animate everything at once

### 3. Use AnimatedBuilder Wisely
```dart
// ✅ Good - only rebuilds animated part
AnimatedBuilder(
  animation: controller,
  builder: (context, child) {
    return Transform.scale(
      scale: scaleAnimation.value,
      child: child,
    );
  },
  child: ExpensiveWidget(), // Built only once
)
```

---

## Checklist for Smooth App

- [ ] Replace all `Navigator.push` with `context.pushSmooth()`
- [ ] Replace all `SnackBar` with `context.showXSnackbar()`
- [ ] Replace all `CircularProgressIndicator` with skeletons
- [ ] Use `AnimatedCard` for all cards
- [ ] Add pull-to-refresh where appropriate
- [ ] Use Hero animations for shared elements
- [ ] Add loading states to all buttons
- [ ] Test on real devices at 60fps
- [ ] Verify animations with `timeDilation = 2.0`
- [ ] Check accessibility with screen reader

---

## Need Help?

### Import Statements
```dart
// Page transitions
import 'package:pos_app/core/animations/page_transitions.dart';

// Animated cards
import 'package:pos_app/core/widgets/animated_card.dart';

// Loading skeletons
import 'package:pos_app/core/widgets/loading_skeleton.dart';

// Smooth scaffold & snackbars
import 'package:pos_app/core/widgets/smooth_scaffold.dart';

// Dashboard base
import 'package:pos_app/core/widgets/dashboard_base.dart';

// Theme
import 'package:pos_app/core/theme/app_theme.dart';
```

---

## Examples by Screen Type

### Dashboard Screen
```dart
class MyDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh logic
        },
        child: SingleChildScrollView(
          child: AnimatedDashboardGrid(
            actions: dashboardActions,
          ),
        ),
      ),
    );
  }
}
```

### List Screen
```dart
class MyListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orders')),
      body: isLoading
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (_, __) => ListItemSkeleton(),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                return AnimatedCard(
                  margin: EdgeInsets.all(8),
                  onTap: () => handleTap(items[index]),
                  child: ListTile(
                    title: Text(items[index].title),
                    subtitle: Text(items[index].subtitle),
                  ),
                );
              },
            ),
    );
  }
}
```

### Form Screen
```dart
class MyFormScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Product')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(/* ... */),
            SizedBox(height: 16),
            TextField(/* ... */),
            SizedBox(height: 24),
            SmoothButton(
              label: 'Save Product',
              icon: Icons.save_rounded,
              isLoading: isSaving,
              onPressed: () => saveProduct(),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

That's it! You're now ready to build smooth, modern Material 3 apps. 🚀
