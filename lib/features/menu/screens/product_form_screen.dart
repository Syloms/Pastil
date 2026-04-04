import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/local_database.dart';
import '../../../core/providers/auth_provider.dart';
import '../providers/menu_provider.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? productId;

  const ProductFormScreen({super.key, this.categoryId, this.productId});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isAddon = false;
  bool _isAvailable = true;
  bool _isLoading = false;
  ProductsTableData? _existingProduct;

  bool get isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    final db = ref.read(databaseProvider);
    final products = await db.getAllProducts();
    final product = products.firstWhere((p) => p.id == widget.productId);
    setState(() {
      _existingProduct = product;
      _nameController.text = product.name;
      _priceController.text = product.price.toStringAsFixed(2);
      _isAddon = product.isAddon;
      _isAvailable = product.isAvailable;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final menuService = ref.read(menuServiceProvider);
    final price = double.parse(_priceController.text);

    try {
      if (isEditing && _existingProduct != null) {
        await menuService.updateProduct(
          id: _existingProduct!.id,
          categoryId: _existingProduct!.categoryId,
          name: _nameController.text.trim(),
          price: price,
          isAddon: _isAddon,
          isAvailable: _isAvailable,
          sortOrder: _existingProduct!.sortOrder,
        );
      } else {
        await menuService.addProduct(
          categoryId: widget.categoryId!,
          name: _nameController.text.trim(),
          price: price,
          isAddon: _isAddon,
        );
      }

      ref.invalidate(allCategoriesProvider);
      if (widget.categoryId != null) {
        ref.invalidate(productsByCategoryIdProvider(widget.categoryId!));
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'e.g., Pastil Chicken Floss',
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price (\u20B1)',
                    hintText: '0.00',
                    prefixText: '\u20B1 ',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Required';
                    if (double.tryParse(val) == null) return 'Invalid price';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('This is an add-on / extra'),
                  value: _isAddon,
                  onChanged: (val) => setState(() => _isAddon = val),
                ),
                if (isEditing)
                  SwitchListTile(
                    title: const Text('Available'),
                    value: _isAvailable,
                    onChanged: (val) => setState(() => _isAvailable = val),
                  ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(isEditing ? 'Update' : 'Add Product'),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Product?'),
                          content: const Text('This cannot be undone.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                  foregroundColor: Colors.red),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref
                            .read(menuServiceProvider)
                            .deleteProduct(widget.productId!);
                        ref.invalidate(allCategoriesProvider);
                        if (mounted) context.pop();
                      }
                    },
                    style:
                        OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete Product'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
