import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/local_database.dart';
import '../../../core/models/order.dart';
import '../../../core/providers/auth_provider.dart';
import 'cart_provider.dart';

final orderProvider = Provider<OrderService>((ref) {
  return OrderService(ref.watch(databaseProvider));
});

final todayOrdersProvider = StreamProvider<List<OrdersTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  // Re-fetch when an order is placed
  ref.watch(_orderRefreshProvider);
  return Stream.fromFuture(db.getTodayOrders());
});

// Used to trigger a refresh of today's orders
final _orderRefreshProvider = StateProvider<int>((ref) => 0);

final pendingOrdersProvider = StreamProvider<List<OrdersTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchPendingOrders();
});

class OrderService {
  final LocalDatabase _db;
  static const _uuid = Uuid();

  OrderService(this._db);

  Future<int> placeOrder({
    required CartState cart,
    required PaymentMethod paymentMethod,
    required double amountTendered,
    required String cashierId,
  }) async {
    final orderNumber = await _db.getNextOrderNumber();
    final orderId = _uuid.v4();
    final now = DateTime.now();

    await _db.insertOrder(OrdersTableCompanion(
      id: Value(orderId),
      orderNumber: Value(orderNumber),
      orderType: Value(cart.orderType == OrderType.dineIn ? 'dine_in' : 'takeout'),
      status: const Value('pending'),
      paymentMethod: Value(paymentMethod == PaymentMethod.cash ? 'cash' : 'gcash'),
      subtotal: Value(cart.subtotal),
      amountTendered: Value(amountTendered),
      changeAmount: Value(amountTendered - cart.subtotal),
      cashierId: Value(cashierId),
      createdAt: Value(now),
    ));

    for (final item in cart.items) {
      await _db.insertOrderItem(OrderItemsTableCompanion(
        id: Value(_uuid.v4()),
        orderId: Value(orderId),
        productId: Value(item.product.id),
        productName: Value(item.product.name),
        quantity: Value(item.quantity),
        unitPrice: Value(item.product.price),
        itemTotal: Value(item.total),
        notes: Value(item.notes),
        createdAt: Value(now),
      ));
    }

    return orderNumber;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final order = await _db.getTodayOrders().then(
        (orders) => orders.firstWhere((o) => o.id == orderId));

    await _db.updateOrder(OrdersTableCompanion(
      id: Value(order.id),
      orderNumber: Value(order.orderNumber),
      orderType: Value(order.orderType),
      status: Value(status.name),
      paymentMethod: Value(order.paymentMethod),
      subtotal: Value(order.subtotal),
      amountTendered: Value(order.amountTendered),
      changeAmount: Value(order.changeAmount),
      cashierId: Value(order.cashierId),
      completedAt: status == OrderStatus.done
          ? Value(DateTime.now())
          : Value(order.completedAt),
      createdAt: Value(order.createdAt),
    ));
  }

  Future<List<OrderItemsTableData>> getOrderItems(String orderId) {
    return _db.getOrderItems(orderId);
  }
}
