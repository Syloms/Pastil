import 'package:drift/drift.dart';

class UsersTable extends Table {
  @override
  String get tableName => 'users';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get pin => text()();
  TextColumn get role => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProductsTable extends Table {
  @override
  String get tableName => 'products';

  TextColumn get id => text()();
  TextColumn get categoryId => text().references(CategoriesTable, #id)();
  TextColumn get name => text()();
  RealColumn get price => real()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  BoolColumn get isAddon => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class IngredientsTable extends Table {
  @override
  String get tableName => 'ingredients';

  TextColumn get id => text()();
  TextColumn get productId => text().references(ProductsTable, #id)();
  TextColumn get name => text()();
  RealColumn get costPerUnit => real()();
  TextColumn get unit => text()();
  RealColumn get qtyPerProduct => real()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrdersTable extends Table {
  @override
  String get tableName => 'orders';

  TextColumn get id => text()();
  IntColumn get orderNumber => integer()();
  TextColumn get orderType => text()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))();
  TextColumn get paymentMethod => text()();
  RealColumn get subtotal => real()();
  RealColumn get amountTendered => real()();
  RealColumn get changeAmount => real()();
  TextColumn get cashierId => text().references(UsersTable, #id)();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderItemsTable extends Table {
  @override
  String get tableName => 'order_items';

  TextColumn get id => text()();
  TextColumn get orderId => text().references(OrdersTable, #id)();
  TextColumn get productId => text().references(ProductsTable, #id)();
  TextColumn get productName => text()();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  RealColumn get itemTotal => real()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyCountersTable extends Table {
  @override
  String get tableName => 'daily_counters';

  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get lastOrderNumber => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueueTable extends Table {
  @override
  String get tableName => 'sync_queue';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get tableName_ => text().named('table_name')();
  TextColumn get recordId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
