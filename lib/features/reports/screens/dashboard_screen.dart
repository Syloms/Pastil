import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/daily_summary.dart';
import '../../../core/providers/auth_provider.dart';

final todaySummaryProvider = FutureProvider<DailySummary>((ref) async {
  final db = ref.watch(databaseProvider);
  final orders = await db.getTodayOrders();

  final doneOrders =
      orders.where((o) => o.status == 'done' || o.status == 'pending' || o.status == 'preparing').toList();
  final totalSales = doneOrders.fold(0.0, (sum, o) => sum + o.subtotal);
  final cashSales = doneOrders
      .where((o) => o.paymentMethod == 'cash')
      .fold(0.0, (sum, o) => sum + o.subtotal);
  final gcashSales = doneOrders
      .where((o) => o.paymentMethod == 'gcash')
      .fold(0.0, (sum, o) => sum + o.subtotal);
  final dineInCount =
      doneOrders.where((o) => o.orderType == 'dine_in').length;
  final takeoutCount =
      doneOrders.where((o) => o.orderType == 'takeout').length;

  return DailySummary(
    date: DateTime.now(),
    totalSales: totalSales,
    totalOrders: doneOrders.length,
    averageOrderValue:
        doneOrders.isEmpty ? 0 : totalSales / doneOrders.length,
    cashSales: cashSales,
    gcashSales: gcashSales,
    dineInCount: dineInCount,
    takeoutCount: takeoutCount,
  );
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(todaySummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Summary - ${DateFormat.yMMMd().format(DateTime.now())}",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            summaryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (summary) => _buildSummaryCards(context, summary),
            ),
            const SizedBox(height: 32),
            Text('Quick Actions',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _buildActionGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, DailySummary summary) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _SummaryCard(
          title: 'Total Sales',
          value: '\u20B1${summary.totalSales.toStringAsFixed(2)}',
          icon: Icons.attach_money,
          color: Colors.green,
        ),
        _SummaryCard(
          title: 'Orders',
          value: '${summary.totalOrders}',
          icon: Icons.receipt_long,
          color: Colors.blue,
        ),
        _SummaryCard(
          title: 'Avg. Order',
          value: '\u20B1${summary.averageOrderValue.toStringAsFixed(2)}',
          icon: Icons.trending_up,
          color: Colors.orange,
        ),
        _SummaryCard(
          title: 'Cash / GCash',
          value:
              '\u20B1${summary.cashSales.toStringAsFixed(0)} / \u20B1${summary.gcashSales.toStringAsFixed(0)}',
          icon: Icons.payment,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _ActionCard(
          title: 'Menu\nManagement',
          icon: Icons.restaurant_menu,
          onTap: () => context.push('/menu-management'),
        ),
        _ActionCard(
          title: 'Daily\nSales',
          icon: Icons.bar_chart,
          onTap: () => context.push('/daily-sales'),
        ),
        _ActionCard(
          title: 'Cost\nCalculator',
          icon: Icons.calculate,
          onTap: () => context.push('/cost-calculator'),
        ),
        _ActionCard(
          title: 'Users',
          icon: Icons.people,
          onTap: () => _showUserManagement(context),
        ),
      ],
    );
  }

  void _showUserManagement(BuildContext context) {
    // Placeholder - will be expanded
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User management coming soon')),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
