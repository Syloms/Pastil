import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/order.dart';
import '../../../core/providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  String _amountStr = '';
  bool _isProcessing = false;
  int? _orderNumber;

  double get _amount => double.tryParse(_amountStr) ?? 0;

  void _onNumberPressed(String num) {
    setState(() => _amountStr += num);
  }

  void _onBackspace() {
    if (_amountStr.isNotEmpty) {
      setState(() => _amountStr = _amountStr.substring(0, _amountStr.length - 1));
    }
  }

  void _onClear() {
    setState(() => _amountStr = '');
  }

  void _setExactAmount(double amount) {
    setState(() => _amountStr = amount.toStringAsFixed(0));
  }

  Future<void> _processPayment() async {
    final cart = ref.read(cartProvider);
    final auth = ref.read(authProvider);
    final orderService = ref.read(orderProvider);

    if (_paymentMethod == PaymentMethod.cash && _amount < cart.subtotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient amount')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final amountTendered =
          _paymentMethod == PaymentMethod.gcash ? cart.subtotal : _amount;

      final orderNum = await orderService.placeOrder(
        cart: cart,
        paymentMethod: _paymentMethod,
        amountTendered: amountTendered,
        cashierId: auth.currentUser!.id,
      );

      setState(() {
        _orderNumber = orderNum;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _startNewOrder() {
    ref.read(cartProvider.notifier).clear();
    context.go('/orders');
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    // Show order confirmation
    if (_orderNumber != null) {
      return _OrderConfirmation(
        orderNumber: _orderNumber!,
        onNewOrder: _startNewOrder,
      );
    }

    final change = _amount - cart.subtotal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Row(
        children: [
          // Left - Order summary
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Summary',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: cart.items.length,
                      itemBuilder: (context, index) {
                        final item = cart.items[index];
                        return ListTile(
                          dense: true,
                          title: Text(item.product.name),
                          trailing: Text(
                            '${item.quantity}x  \u20B1${item.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                      Text(
                        '\u20B1${cart.subtotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Payment method selector
                  Row(
                    children: [
                      Expanded(
                        child: _PaymentMethodButton(
                          label: 'Cash',
                          icon: Icons.money,
                          isSelected: _paymentMethod == PaymentMethod.cash,
                          onTap: () =>
                              setState(() => _paymentMethod = PaymentMethod.cash),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PaymentMethodButton(
                          label: 'GCash',
                          icon: Icons.phone_android,
                          isSelected: _paymentMethod == PaymentMethod.gcash,
                          onTap: () =>
                              setState(() => _paymentMethod = PaymentMethod.gcash),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Right - Amount entry
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.grey[50],
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_paymentMethod == PaymentMethod.cash) ...[
                    // Amount display
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          const Text('Amount Tendered',
                              style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                          Text(
                            '\u20B1${_amountStr.isEmpty ? '0' : _amountStr}',
                            style: const TextStyle(
                                fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                          if (_amount >= cart.subtotal) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Change: \u20B1${change.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Quick amount buttons
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _quickAmountBtn(cart.subtotal),
                        _quickAmountBtn(50),
                        _quickAmountBtn(100),
                        _quickAmountBtn(200),
                        _quickAmountBtn(500),
                        _quickAmountBtn(1000),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Number pad
                    Expanded(child: _buildNumPad()),
                  ] else ...[
                    // GCash - just show confirm
                    const Spacer(),
                    Icon(Icons.phone_android,
                        size: 80, color: Colors.blue[700]),
                    const SizedBox(height: 16),
                    const Text(
                      'GCash Payment',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\u20B1${cart.subtotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Confirm after receiving GCash payment'),
                    const Spacer(),
                  ],
                  const SizedBox(height: 12),
                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isProcessing
                          ? null
                          : (_paymentMethod == PaymentMethod.gcash ||
                                  _amount >= cart.subtotal)
                              ? _processPayment
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: _isProcessing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Confirm Payment',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAmountBtn(double amount) {
    return OutlinedButton(
      onPressed: () => _setExactAmount(amount),
      child: Text('\u20B1${amount.toStringAsFixed(0)}'),
    );
  }

  Widget _buildNumPad() {
    return Column(
      children: [
        for (var row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['C', '0', '<'],
        ])
          Expanded(
            child: Row(
              children: row.map((key) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: ElevatedButton(
                      onPressed: () {
                        if (key == 'C') {
                          _onClear();
                        } else if (key == '<') {
                          _onBackspace();
                        } else {
                          _onNumberPressed(key);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        elevation: 1,
                      ),
                      child: Text(
                        key == '<' ? '\u232B' : key,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _PaymentMethodButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        side: isSelected
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
      ),
    );
  }
}

class _OrderConfirmation extends StatelessWidget {
  final int orderNumber;
  final VoidCallback onNewOrder;

  const _OrderConfirmation({
    required this.orderNumber,
    required this.onNewOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 24),
            const Text(
              'Order Placed!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Order Number', style: TextStyle(color: Colors.grey)),
            Text(
              '#$orderNumber',
              style: TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: onNewOrder,
              icon: const Icon(Icons.add),
              label: const Text('New Order'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
