import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/local_database.dart';
import '../../../core/providers/auth_provider.dart';

final salesByDateProvider =
    FutureProvider.family<List<OrdersTableData>, DateTime>((ref, date) {
  final db = ref.watch(databaseProvider);
  return db.getOrdersByDate(date);
});

class DailySalesScreen extends ConsumerStatefulWidget {
  const DailySalesScreen({super.key});

  @override
  ConsumerState<DailySalesScreen> createState() => _DailySalesScreenState();
}

class _DailySalesScreenState extends ConsumerState<DailySalesScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(salesByDateProvider(_selectedDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Sales'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Date picker bar
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() =>
                      _selectedDate =
                          _selectedDate.subtract(const Duration(days: 1))),
                ),
                TextButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) setState(() => _selectedDate = date);
                  },
                  child: Text(
                    DateFormat.yMMMd().format(_selectedDate),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _selectedDate.isBefore(DateTime.now()
                          .subtract(const Duration(days: 1)))
                      ? () => setState(() => _selectedDate =
                          _selectedDate.add(const Duration(days: 1)))
                      : null,
                ),
              ],
            ),
          ),
          // Sales data
          Expanded(
            child: ordersAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (orders) {
                if (orders.isEmpty) {
                  return const Center(child: Text('No orders for this date'));
                }

                final completedOrders = orders
                    .where((o) => o.status != 'cancelled')
                    .toList();
                final totalSales = completedOrders.fold(
                    0.0, (sum, o) => sum + o.subtotal);
                final cashTotal = completedOrders
                    .where((o) => o.paymentMethod == 'cash')
                    .fold(0.0, (sum, o) => sum + o.subtotal);
                final gcashTotal = completedOrders
                    .where((o) => o.paymentMethod == 'gcash')
                    .fold(0.0, (sum, o) => sum + o.subtotal);

                return Column(
                  children: [
                    // Summary row
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatChip(
                              'Total Sales',
                              '\u20B1${totalSales.toStringAsFixed(2)}',
                              Colors.green),
                          _StatChip('Orders', '${completedOrders.length}',
                              Colors.blue),
                          _StatChip(
                              'Cash',
                              '\u20B1${cashTotal.toStringAsFixed(2)}',
                              Colors.orange),
                          _StatChip(
                              'GCash',
                              '\u20B1${gcashTotal.toStringAsFixed(2)}',
                              Colors.purple),
                        ],
                      ),
                    ),
                    // Order list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final time = order.createdAt != null
                              ? DateFormat.jm().format(order.createdAt!)
                              : '';
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('#${order.orderNumber}'),
                              ),
                              title: Text(
                                '${order.orderType == 'dine_in' ? 'Dine In' : 'Takeout'} - $time',
                              ),
                              subtitle: Text(
                                '${order.paymentMethod.toUpperCase()} | ${order.status}',
                              ),
                              trailing: Text(
                                '\u20B1${order.subtotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: color)),
      ],
    );
  }
}
