import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/user.dart';
import 'auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/orders/screens/order_screen.dart';
import '../../features/kitchen/screens/kitchen_display_screen.dart';
import '../../features/reports/screens/dashboard_screen.dart';
import '../../features/menu/screens/menu_management_screen.dart';
import '../../features/menu/screens/product_form_screen.dart';
import '../../features/cost_calculator/screens/cost_calculator_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/orders/screens/payment_screen.dart';
import '../../features/orders/screens/order_history_screen.dart';
import '../../features/reports/screens/daily_sales_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLoginPage = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginPage) return '/login';
      if (isLoggedIn && isLoginPage) {
        switch (authState.currentUser!.role) {
          case UserRole.owner:
            return '/dashboard';
          case UserRole.cashier:
            return '/orders';
          case UserRole.kitchen:
            return '/kitchen';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Cashier routes
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderScreen(),
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/order-history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      // Kitchen routes
      GoRoute(
        path: '/kitchen',
        builder: (context, state) => const KitchenDisplayScreen(),
      ),
      // Owner routes
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/menu-management',
        builder: (context, state) => const MenuManagementScreen(),
      ),
      GoRoute(
        path: '/product-form',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ProductFormScreen(
            categoryId: extra?['categoryId'] as String?,
            productId: extra?['productId'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/cost-calculator',
        builder: (context, state) => const CostCalculatorScreen(),
      ),
      GoRoute(
        path: '/daily-sales',
        builder: (context, state) => const DailySalesScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
