import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/order_provider.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(todayOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Today's Orders")),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('No orders today'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final time = order.createdAt != null
                  ? DateFormat.jm().format(order.createdAt!)
                  : '';

              Color statusColor;
              switch (order.status) {
                case 'pending':
                  statusColor = Colors.orange;
                  break;
                case 'preparing':
                  statusColor = Colors.blue;
                  break;
                case 'done':
                  statusColor = Colors.green;
                  break;
                case 'cancelled':
                  statusColor = Colors.red;
                  break;
                default:
                  statusColor = Colors.grey;
              }

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      '#${order.orderNumber}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  title: Text(
                    '${order.orderType == 'dine_in' ? 'Dine In' : 'Takeout'} - $time',
                  ),
                  subtitle: Text(
                    '${order.paymentMethod.toUpperCase()} - \u20B1${order.subtotal.toStringAsFixed(2)}',
                  ),
                  trailing: Chip(
                    label: Text(
                      order.status.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11),
                    ),
                    backgroundColor: statusColor,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
