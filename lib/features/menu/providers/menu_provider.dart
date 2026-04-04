import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/local_database.dart';
import '../../../core/providers/auth_provider.dart';

const _uuid = Uuid();

final allCategoriesProvider = FutureProvider<List<CategoriesTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getAllCategories();
});

final productsByCategoryIdProvider =
    FutureProvider.family<List<ProductsTableData>, String>(
        (ref, categoryId) {
  final db = ref.watch(databaseProvider);
  return db.getProductsByCategory(categoryId);
});

final menuServiceProvider = Provider<MenuService>((ref) {
  return MenuService(ref.watch(databaseProvider));
});

class MenuService {
  final LocalDatabase _db;

  MenuService(this._db);

  // Categories
  Future<void> addCategory(String name) async {
    final categories = await _db.getAllCategories();
    await _db.insertCategory(CategoriesTableCompanion(
      id: Value(_uuid.v4()),
      name: Value(name),
      sortOrder: Value(categories.length),
      isActive: const Value(true),
    ));
  }

  Future<void> updateCategoryName(String id, String name) async {
    final cat = await _db.getAllCategories().then(
        (cats) => cats.firstWhere((c) => c.id == id));
    await _db.updateCategory(CategoriesTableCompanion(
      id: Value(cat.id),
      name: Value(name),
      sortOrder: Value(cat.sortOrder),
      isActive: Value(cat.isActive),
      createdAt: Value(cat.createdAt),
    ));
  }

  Future<void> toggleCategoryActive(String id, bool isActive) async {
    final cat = await _db.getAllCategories().then(
        (cats) => cats.firstWhere((c) => c.id == id));
    await _db.updateCategory(CategoriesTableCompanion(
      id: Value(cat.id),
      name: Value(cat.name),
      sortOrder: Value(cat.sortOrder),
      isActive: Value(isActive),
      createdAt: Value(cat.createdAt),
    ));
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
  }

  // Products
  Future<void> addProduct({
    required String categoryId,
    required String name,
    required double price,
    bool isAddon = false,
  }) async {
    final products = await _db.getProductsByCategory(categoryId);
    await _db.insertProduct(ProductsTableCompanion(
      id: Value(_uuid.v4()),
      categoryId: Value(categoryId),
      name: Value(name),
      price: Value(price),
      isAvailable: const Value(true),
      isAddon: Value(isAddon),
      sortOrder: Value(products.length),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> updateProduct({
    required String id,
    required String categoryId,
    required String name,
    required double price,
    required bool isAddon,
    required bool isAvailable,
    required int sortOrder,
  }) async {
    await _db.updateProduct(ProductsTableCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      name: Value(name),
      price: Value(price),
      isAvailable: Value(isAvailable),
      isAddon: Value(isAddon),
      sortOrder: Value(sortOrder),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> toggleProductAvailability(String id, bool isAvailable) async {
    final products = await _db.getAllProducts();
    final product = products.firstWhere((p) => p.id == id);
    await _db.updateProduct(ProductsTableCompanion(
      id: Value(product.id),
      categoryId: Value(product.categoryId),
      name: Value(product.name),
      price: Value(product.price),
      isAvailable: Value(isAvailable),
      isAddon: Value(product.isAddon),
      sortOrder: Value(product.sortOrder),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> deleteProduct(String id) async {
    await _db.deleteProduct(id);
  }
}
