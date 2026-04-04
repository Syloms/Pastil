import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'local_tables.dart';

part 'local_database.g.dart';

@DriftDatabase(tables: [
  UsersTable,
  CategoriesTable,
  ProductsTable,
  IngredientsTable,
  OrdersTable,
  OrderItemsTable,
  DailyCountersTable,
  SyncQueueTable,
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // --- Users ---
  Future<List<UsersTableData>> getAllUsers() => select(usersTable).get();

  Future<UsersTableData?> getUserByPin(String pin) =>
      (select(usersTable)..where((t) => t.pin.equals(pin))).getSingleOrNull();

  Future<int> insertUser(UsersTableCompanion user) =>
      into(usersTable).insert(user);

  Future<bool> updateUser(UsersTableCompanion user) =>
      update(usersTable).replace(user);

  Future<int> deleteUser(String id) =>
      (delete(usersTable)..where((t) => t.id.equals(id))).go();

  // --- Categories ---
  Stream<List<CategoriesTableData>> watchActiveCategories() =>
      (select(categoriesTable)
            ..where((t) => t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  Future<List<CategoriesTableData>> getAllCategories() =>
      (select(categoriesTable)
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Future<int> insertCategory(CategoriesTableCompanion category) =>
      into(categoriesTable).insert(category);

  Future<bool> updateCategory(CategoriesTableCompanion category) =>
      update(categoriesTable).replace(category);

  Future<int> deleteCategory(String id) =>
      (delete(categoriesTable)..where((t) => t.id.equals(id))).go();

  // --- Products ---
  Stream<List<ProductsTableData>> watchProductsByCategory(String categoryId) =>
      (select(productsTable)
            ..where((t) =>
                t.categoryId.equals(categoryId) &
                t.isAvailable.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  Future<List<ProductsTableData>> getProductsByCategory(String categoryId) =>
      (select(productsTable)
            ..where((t) => t.categoryId.equals(categoryId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Future<List<ProductsTableData>> getAllProducts() =>
      select(productsTable).get();

  Future<int> insertProduct(ProductsTableCompanion product) =>
      into(productsTable).insert(product);

  Future<bool> updateProduct(ProductsTableCompanion product) =>
      update(productsTable).replace(product);

  Future<int> deleteProduct(String id) =>
      (delete(productsTable)..where((t) => t.id.equals(id))).go();

  // --- Ingredients ---
  Future<List<IngredientsTableData>> getIngredientsByProduct(
          String productId) =>
      (select(ingredientsTable)
            ..where((t) => t.productId.equals(productId)))
          .get();

  Future<int> insertIngredient(IngredientsTableCompanion ingredient) =>
      into(ingredientsTable).insert(ingredient);

  Future<bool> updateIngredient(IngredientsTableCompanion ingredient) =>
      update(ingredientsTable).replace(ingredient);

  Future<int> deleteIngredient(String id) =>
      (delete(ingredientsTable)..where((t) => t.id.equals(id))).go();

  // --- Orders ---
  Future<int> insertOrder(OrdersTableCompanion order) =>
      into(ordersTable).insert(order);

  Future<bool> updateOrder(OrdersTableCompanion order) =>
      update(ordersTable).replace(order);

  Stream<List<OrdersTableData>> watchPendingOrders() => (select(ordersTable)
        ..where(
            (t) => t.status.isIn(['pending', 'preparing']))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Future<List<OrdersTableData>> getTodayOrders() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(ordersTable)
          ..where((t) =>
              t.createdAt.isBiggerOrEqualValue(startOfDay) &
              t.createdAt.isSmallerThanValue(endOfDay))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<List<OrdersTableData>> getOrdersByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (select(ordersTable)
          ..where((t) =>
              t.createdAt.isBiggerOrEqualValue(startOfDay) &
              t.createdAt.isSmallerThanValue(endOfDay))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  // --- Order Items ---
  Future<int> insertOrderItem(OrderItemsTableCompanion item) =>
      into(orderItemsTable).insert(item);

  Future<List<OrderItemsTableData>> getOrderItems(String orderId) =>
      (select(orderItemsTable)..where((t) => t.orderId.equals(orderId))).get();

  // --- Daily Counters ---
  Future<int> getNextOrderNumber() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = today.toIso8601String();

    final existing = await (select(dailyCountersTable)
          ..where((t) => t.id.equals(todayStr)))
        .getSingleOrNull();

    if (existing != null) {
      final next = existing.lastOrderNumber + 1;
      await (update(dailyCountersTable)
            ..where((t) => t.id.equals(todayStr)))
          .write(DailyCountersTableCompanion(
        lastOrderNumber: Value(next),
      ));
      return next;
    } else {
      await into(dailyCountersTable).insert(DailyCountersTableCompanion(
        id: Value(todayStr),
        date: Value(today),
        lastOrderNumber: const Value(1),
      ));
      return 1;
    }
  }

  // --- Sync Queue ---
  Future<int> addToSyncQueue(SyncQueueTableCompanion entry) =>
      into(syncQueueTable).insert(entry);

  Future<List<SyncQueueTableData>> getUnsyncedEntries() =>
      (select(syncQueueTable)..where((t) => t.synced.equals(false))).get();

  Future<void> markSynced(int id) =>
      (update(syncQueueTable)..where((t) => t.id.equals(id)))
          .write(const SyncQueueTableCompanion(synced: Value(true)));
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pastil_pos.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
