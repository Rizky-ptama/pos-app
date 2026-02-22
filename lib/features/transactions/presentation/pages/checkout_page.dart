import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/features/transactions/presentation/providers/cart_provider.dart';
import 'package:pos_app/features/transactions/presentation/providers/transaction_provider.dart';

/// Checkout page for selecting payment method and completing transaction
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;
  _TransactionStatus _selectedStatus = _TransactionStatus.completed;
  final _customerNameController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _customerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final checkoutState = ref.watch(checkoutProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Handle checkout success - navigate to receipt
    if (checkoutState.isSuccess && checkoutState.transaction != null) {
      final transactionId = checkoutState.transaction!.id;
      // Reset state and navigate after frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(checkoutProvider.notifier).reset();
        context.go('/receipt/$transactionId');
      });
      // Show loading while transitioning
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Menyimpan transaksi...',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    // Handle checkout error
    ref.listen<CheckoutState>(checkoutProvider, (previous, next) {
      if (next.hasError && previous?.hasError != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Terjadi kesalahan'),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    });

    // Redirect if cart is empty
    if (cart.isEmpty && !checkoutState.isProcessing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/cart');
      });
      return const SizedBox();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            _SectionTitle(title: 'Ringkasan Pesanan'),
            const SizedBox(height: 12),
            _OrderSummaryCard(cart: cart),
            const SizedBox(height: 24),

            // Payment Method
            _SectionTitle(title: 'Metode Pembayaran'),
            const SizedBox(height: 12),
            _PaymentMethodSelector(
              selectedMethod: _selectedPaymentMethod,
              onMethodSelected: (method) {
                setState(() => _selectedPaymentMethod = method);
              },
            ),
            const SizedBox(height: 24),

            // Transaction Status
            _SectionTitle(title: 'Status Transaksi'),
            const SizedBox(height: 12),
            _TransactionStatusSelector(
              selectedStatus: _selectedStatus,
              onStatusSelected: (status) {
                setState(() => _selectedStatus = status);
              },
            ),
            const SizedBox(height: 24),

            // Customer Info (Optional)
            _SectionTitle(title: 'Info Pelanggan (Opsional)'),
            const SizedBox(height: 12),
            TextField(
              controller: _customerNameController,
              decoration: const InputDecoration(
                labelText: 'Nama Pelanggan',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                prefixIcon: Icon(Icons.note_outlined),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 100), // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar: _CheckoutBottomBar(
        total: cart.formattedTotal,
        isProcessing: checkoutState.isProcessing,
        onCheckout: () => _processCheckout(),
      ),
    );
  }

  Future<void> _processCheckout() async {
    final checkoutController = ref.read(checkoutProvider.notifier);

    await checkoutController.checkout(
      paymentMethod: _selectedPaymentMethod,
      customerName: _customerNameController.text.trim().isEmpty
          ? null
          : _customerNameController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
  }
}

/// Section title widget
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

/// Order summary card
class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.cart});

  final dynamic cart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Item list
            ...cart.items.map<Widget>((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.product.name} x${item.quantity}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        item.formattedSubtotal,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  cart.formattedTotal,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Payment method selector
class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod> onMethodSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PaymentMethodTile(
          method: PaymentMethod.cash,
          icon: Icons.money,
          title: 'Tunai',
          subtitle: 'Pembayaran dengan uang tunai',
          isSelected: selectedMethod == PaymentMethod.cash,
          onTap: () => onMethodSelected(PaymentMethod.cash),
        ),
        const SizedBox(height: 8),
        _PaymentMethodTile(
          method: PaymentMethod.transfer,
          icon: Icons.account_balance,
          title: 'Transfer Bank',
          subtitle: 'Transfer via rekening bank',
          isSelected: false,
          isDisabled: true,
          onTap: () {},
        ),
        const SizedBox(height: 8),
        _PaymentMethodTile(
          method: PaymentMethod.qris,
          icon: Icons.qr_code,
          title: 'QRIS',
          subtitle: 'Scan QR untuk pembayaran',
          isSelected: false,
          isDisabled: true,
          onTap: () {},
        ),
      ],
    );
  }
}

/// Payment method tile
class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.isDisabled = false,
  });

  final PaymentMethod method;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Opacity(
      opacity: isDisabled ? 0.6 : 1.0,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isDisabled
                ? colorScheme.outline.withValues(alpha: 0.2)
                : isSelected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDisabled
                        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                        : isSelected
                            ? colorScheme.primaryContainer
                            : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isDisabled
                        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
                        : isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDisabled
                                  ? colorScheme.onSurface.withValues(alpha: 0.5)
                                  : null,
                            ),
                          ),
                          if (isDisabled) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Soon',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDisabled
                              ? colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected && !isDisabled)
                  Icon(
                    Icons.check_circle,
                    color: colorScheme.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Checkout bottom bar
class _CheckoutBottomBar extends StatelessWidget {
  const _CheckoutBottomBar({
    required this.total,
    required this.isProcessing,
    required this.onCheckout,
  });

  final String total;
  final bool isProcessing;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Pembayaran',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    total,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: isProcessing ? null : onCheckout,
              icon: isProcessing
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.check),
              label: Text(isProcessing ? 'Memproses...' : 'Konfirmasi'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Transaction status enum
enum _TransactionStatus {
  completed,
  pending,
  debt,
}

/// Transaction status selector
class _TransactionStatusSelector extends StatelessWidget {
  const _TransactionStatusSelector({
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final _TransactionStatus selectedStatus;
  final ValueChanged<_TransactionStatus> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        _StatusChip(
          label: 'Selesai',
          icon: Icons.check_circle_outline,
          isSelected: selectedStatus == _TransactionStatus.completed,
          color: colorScheme.primary,
          onTap: () => onStatusSelected(_TransactionStatus.completed),
        ),
        const SizedBox(width: 8),
        _StatusChip(
          label: 'Belum Selesai',
          icon: Icons.schedule,
          isSelected: selectedStatus == _TransactionStatus.pending,
          color: Colors.orange,
          onTap: () => onStatusSelected(_TransactionStatus.pending),
        ),
        const SizedBox(width: 8),
        _StatusChip(
          label: 'Hutang',
          icon: Icons.account_balance_wallet_outlined,
          isSelected: selectedStatus == _TransactionStatus.debt,
          color: colorScheme.error,
          onTap: () => onStatusSelected(_TransactionStatus.debt),
        ),
      ],
    );
  }
}

/// Status chip widget
class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : colorScheme.outline.withValues(alpha: 0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? color : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? color : colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
