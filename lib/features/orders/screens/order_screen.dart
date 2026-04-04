import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/local_database.dart';
import '../../../core/models/order.dart';
import '../../../core/providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/menu_grid.dart';
import '../widgets/cart_panel.dart';

final menuCategoriesProvider =
    StreamProvider<List<CategoriesTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchActiveCategories();
});

class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(menuCategoriesProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Order'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/order-history'),
            tooltip: 'Order History',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Text('No categories found. Ask the owner to set up the menu.'),
            );
          }

          _tabController ??= TabController(
            length: categories.length,
            vsync: this,
          );

          // Rebuild tab controller if category count changes
          if (_tabController!.length != categories.length) {
            _tabController!.dispose();
            _tabController = TabController(
              length: categories.length,
              vsync: this,
            );
          }

          return Row(
            children: [
              // Left side - Menu
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    // Order type toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      color: Colors.white,
                      child: Row(
                        children: [
                          _OrderTypeChip(
                            label: 'Dine In',
                            icon: Icons.restaurant,
                            isSelected: cart.orderType == OrderType.dineIn,
                            onTap: () => ref
                                .read(cartProvider.notifier)
                                .setOrderType(OrderType.dineIn),
                          ),
                          const SizedBox(width: 8),
                          _OrderTypeChip(
                            label: 'Takeout',
                            icon: Icons.takeout_dining,
                            isSelected: cart.orderType == OrderType.takeout,
                            onTap: () => ref
                                .read(cartProvider.notifier)
                                .setOrderType(OrderType.takeout),
                          ),
                        ],
                      ),
                    ),
                    // Category tabs
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabs: categories
                          .map((cat) => Tab(text: cat.name))
                          .toList(),
                    ),
                    // Product grid
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: categories.map((cat) {
                          return MenuGrid(categoryId: cat.id);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              // Right side - Cart
              const Expanded(
                flex: 2,
                child: CartPanel(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderTypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
    );
  }
}
