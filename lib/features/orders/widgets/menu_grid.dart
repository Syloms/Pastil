import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/local_database.dart';
import '../../../core/models/product.dart';
import '../../../core/providers/auth_provider.dart';
import '../providers/cart_provider.dart';

final productsByCategoryProvider =
    StreamProvider.family<List<ProductsTableData>, String>((ref, categoryId) {
  final db = ref.watch(databaseProvider);
  return db.watchProductsByCategory(categoryId);
});

class MenuGrid extends ConsumerWidget {
  final String categoryId;

  const MenuGrid({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsByCategoryProvider(categoryId));

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (products) {
        if (products.isEmpty) {
          return const Center(child: Text('No products in this category'));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return _ProductTile(product: product);
          },
        );
      },
    );
  }
}

class _ProductTile extends ConsumerWidget {
  final ProductsTableData product;

  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ref.read(cartProvider.notifier).addProduct(
                Product(
                  id: product.id,
                  categoryId: product.categoryId,
                  name: product.name,
                  price: product.price,
                  isAvailable: product.isAvailable,
                  isAddon: product.isAddon,
                  sortOrder: product.sortOrder,
                ),
              );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                product.isAddon ? Icons.add_circle_outline : Icons.lunch_dining,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\u20B1${product.price.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
