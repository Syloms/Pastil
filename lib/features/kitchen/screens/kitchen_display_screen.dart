import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/local_database.dart';
import '../../../core/models/order.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../orders/providers/order_provider.dart';

class KitchenDisplayScreen extends ConsumerStatefulWidget {
  const KitchenDisplayScreen({super.key});

  @override
  ConsumerState<KitchenDisplayScreen> createState() =>
      _KitchenDisplayScreenState();
}

class _KitchenDisplayScreenState extends ConsumerState<KitchenDisplayScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Refresh every 30s to update elapsed time display
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendingAsync = ref.watch(pendingOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Display'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: pendingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No pending orders',
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  Text(
                    'New orders will appear here',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _OrderCard(order: orders[index]);
            },
          );
        },
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final OrdersTableData order;

  const _OrderCard({required this.order});

  Color _getCardColor() {
    if (order.createdAt == null) return AppTheme.orderPending;
    final elapsed = DateTime.now().difference(order.createdAt!).inMinutes;
    if (elapsed >= AppConstants.orderCriticalMinutes) {
      return AppTheme.orderCritical;
    }
    if (elapsed >= AppConstants.orderWarningMinutes) {
      return AppTheme.orderWarning;
    }
    return AppTheme.orderPending;
  }

  String _getElapsedTime() {
    if (order.createdAt == null) return '';
    final elapsed = DateTime.now().difference(order.createdAt!);
    if (elapsed.inMinutes < 1) return 'Just now';
    return '${elapsed.inMinutes} min ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final orderService = ref.watch(orderProvider);
    final isDineIn = order.orderType == 'dine_in';

    return Card(
      color: _getCardColor(),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showCompleteDialog(context, ref, orderService),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${order.orderNumber}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Chip(
                    label: Text(
                      isDineIn ? 'DINE IN' : 'TAKEOUT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor:
                        isDineIn ? AppTheme.dineInColor : AppTheme.takeoutColor,
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _getElapsedTime(),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const Divider(),
              // Order items
              Expanded(
                child: FutureBuilder<List<OrderItemsTableData>>(
                  future: db.getOrderItems(order.id),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    return ListView.builder(
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final item = snapshot.data![index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Text(
                                '${item.quantity}x',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.productName,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              // Tap to complete hint
              Center(
                child: Text(
                  'Tap to mark done',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCompleteDialog(
      BuildContext context, WidgetRef ref, OrderService orderService) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Complete Order #${order.orderNumber}?'),
        content: const Text('Mark this order as done?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await orderService.updateOrderStatus(
                  order.id, OrderStatus.done);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
