import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../../../core/database/local_database.dart';
import '../../../core/providers/auth_provider.dart';

final allProductsForCostProvider =
    FutureProvider<List<ProductsTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getAllProducts();
});

final ingredientsForProductProvider =
    FutureProvider.family<List<IngredientsTableData>, String>(
        (ref, productId) {
  final db = ref.watch(databaseProvider);
  return db.getIngredientsByProduct(productId);
});

class CostCalculatorScreen extends ConsumerStatefulWidget {
  const CostCalculatorScreen({super.key});

  @override
  ConsumerState<CostCalculatorScreen> createState() =>
      _CostCalculatorScreenState();
}

class _CostCalculatorScreenState extends ConsumerState<CostCalculatorScreen> {
  String? _selectedProductId;

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(allProductsForCostProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cost Calculator'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Row(
        children: [
          // Left - Product list
          Expanded(
            flex: 2,
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (products) {
                if (products.isEmpty) {
                  return const Center(child: Text('No products yet'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final isSelected = product.id == _selectedProductId;
                    return Card(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                            'Selling price: \u20B1${product.price.toStringAsFixed(2)}'),
                        onTap: () =>
                            setState(() => _selectedProductId = product.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Right - Ingredients & cost breakdown
          Expanded(
            flex: 3,
            child: _selectedProductId == null
                ? const Center(
                    child: Text('Select a product to view cost breakdown'))
                : _IngredientPanel(
                    productId: _selectedProductId!,
                    key: ValueKey(_selectedProductId),
                  ),
          ),
        ],
      ),
    );
  }
}

class _IngredientPanel extends ConsumerWidget {
  final String productId;

  const _IngredientPanel({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingredientsAsync =
        ref.watch(ingredientsForProductProvider(productId));
    final productsAsync = ref.watch(allProductsForCostProvider);

    return ingredientsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (ingredients) {
        final totalCost = ingredients.fold(
            0.0, (sum, i) => sum + (i.costPerUnit * i.qtyPerProduct));

        final sellingPrice = productsAsync.whenOrNull(
              data: (products) =>
                  products.firstWhere((p) => p.id == productId).price,
            ) ??
            0.0;

        final profit = sellingPrice - totalCost;
        final margin =
            sellingPrice > 0 ? (profit / sellingPrice * 100) : 0.0;

        return Column(
          children: [
            // Cost summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _CostStat(
                      label: 'Total Cost',
                      value: '\u20B1${totalCost.toStringAsFixed(2)}',
                      color: Colors.red),
                  _CostStat(
                      label: 'Selling Price',
                      value: '\u20B1${sellingPrice.toStringAsFixed(2)}',
                      color: Colors.blue),
                  _CostStat(
                      label: 'Profit',
                      value: '\u20B1${profit.toStringAsFixed(2)}',
                      color: profit >= 0 ? Colors.green : Colors.red),
                  _CostStat(
                      label: 'Margin',
                      value: '${margin.toStringAsFixed(1)}%',
                      color: margin >= 0 ? Colors.green : Colors.red),
                ],
              ),
            ),
            // Ingredient list header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text('Ingredients',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () =>
                        _showAddIngredientDialog(context, ref),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
            ),
            // Ingredients
            Expanded(
              child: ingredients.isEmpty
                  ? const Center(
                      child:
                          Text('No ingredients added. Tap + to add one.'))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: ingredients.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final ing = ingredients[index];
                        final cost = ing.costPerUnit * ing.qtyPerProduct;
                        return ListTile(
                          title: Text(ing.name),
                          subtitle: Text(
                            '${ing.qtyPerProduct} ${ing.unit} x \u20B1${ing.costPerUnit.toStringAsFixed(2)}/${ing.unit}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '\u20B1${cost.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 20, color: Colors.red),
                                onPressed: () async {
                                  final db = ref.read(databaseProvider);
                                  await db.deleteIngredient(ing.id);
                                  ref.invalidate(
                                      ingredientsForProductProvider(
                                          productId));
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showAddIngredientDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    String unit = 'g';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Ingredient'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'Ingredient name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costCtrl,
                decoration:
                    const InputDecoration(labelText: 'Cost per unit (\u20B1)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Qty per product'),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,3}')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: unit,
                    items: ['g', 'kg', 'pcs', 'ml', 'L', 'tbsp', 'cup']
                        .map((u) =>
                            DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) =>
                        setDialogState(() => unit = val ?? 'g'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    costCtrl.text.isEmpty ||
                    qtyCtrl.text.isEmpty) return;

                final db = ref.read(databaseProvider);
                await db.insertIngredient(IngredientsTableCompanion(
                  id: Value(const Uuid().v4()),
                  productId: Value(productId),
                  name: Value(nameCtrl.text.trim()),
                  costPerUnit: Value(double.parse(costCtrl.text)),
                  unit: Value(unit),
                  qtyPerProduct: Value(double.parse(qtyCtrl.text)),
                ));

                ref.invalidate(ingredientsForProductProvider(productId));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CostStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CostStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style:
              TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
        ),
      ],
    );
  }
}
