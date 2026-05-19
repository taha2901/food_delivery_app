import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/features/home/cart/viewmodel/cart_viewmodel.dart';
import 'package:food_delivery/features/home/profile/viewmodel/profile_viewmodel.dart';
import 'package:food_delivery/features/payment/view/payment_screen.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartViewModel>(
      builder: (context, cart, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            title: Text('My Cart', style: AppTextStyles.h3),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (!cart.isEmpty)
                TextButton(
                  onPressed: () => _confirmClear(context, cart),
                  child: Text(
                    'Clear',
                    style:
                        AppTextStyles.label.copyWith(color: AppColors.error),
                  ),
                ),
            ],
          ),
          body: cart.isEmpty
              ? _EmptyCart()
              : Column(
                  children: [
                    // ── Restaurant label ─────────────────────
                    Container(
                      color: AppColors.surface,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Row(
                        children: [
                          const Icon(Icons.storefront_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            cart.restaurantName ?? '',
                            style: AppTextStyles.label
                                .copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.divider),

                    // ── Items list ───────────────────────────
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final ci = cart.items[i];
                          return _CartItemRow(
                            cartItem: ci,
                            onAdd: () =>
                                cart.addItem(ci.item, cart.restaurantId!, cart.restaurantName!),
                            onRemove: () => cart.removeItem(ci.item.id),
                            onDelete: () => cart.deleteItem(ci.item.id),
                          );
                        },
                      ),
                    ),

                    // ── Summary + checkout ───────────────────
                    _OrderSummary(cart: cart),
                  ],
                ),
        );
      },
    );
  }

  void _confirmClear(BuildContext context, CartViewModel cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lg),
        title: Text('Clear Cart?', style: AppTextStyles.h3),
        content: Text(
          'This will remove all items from your cart.',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                    AppTextStyles.label.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Clear',
                style: AppTextStyles.label.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CartItemRow
// ─────────────────────────────────────────────
class _CartItemRow extends StatelessWidget {
  final CartItem cartItem;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const _CartItemRow({
    required this.cartItem,
    required this.onAdd,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final item = cartItem.item;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.md,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            AppNetworkImage(
              url: item.imageUrl,
              width: 70,
              height: 70,
              borderRadius: AppRadius.sm,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTextStyles.h4),
                  const SizedBox(height: 4),
                  Text(
                    item.priceLabel,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.textHint),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove_rounded,
                      onTap: onRemove,
                    ),
                    const SizedBox(width: 12),
                    Text('${cartItem.quantity}',
                        style: AppTextStyles.h4),
                    const SizedBox(width: 12),
                    _QtyButton(
                      icon: Icons.add_rounded,
                      onTap: onAdd,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  cartItem.totalLabel,
                  style: AppTextStyles.label
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _QtyButton(
      {required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 14,
          color: filled ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// OrderSummary
// ─────────────────────────────────────────────
class _OrderSummary extends StatelessWidget {
  final CartViewModel cart;
  const _OrderSummary({required this.cart});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>().profile;
    PaymentMethod? selectedPaymentMethod;
    if (profile != null && profile.paymentMethods.isNotEmpty) {
      selectedPaymentMethod = profile.paymentMethods.firstWhere(
        (item) => item.id == profile.defaultPaymentMethodId,
        orElse: () => profile.paymentMethods.first,
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'Subtotal', value: cart.subtotalLabel),
          const SizedBox(height: 8),
          _SummaryRow(
            label: 'Delivery fee',
            value: cart.deliveryFeeLabel,
            highlight: cart.deliveryFee == 0,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.divider),
          ),
          _SummaryRow(
            label: 'Total',
            value: cart.totalLabel,
            bold: true,
          ),
          if (selectedPaymentMethod != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Pay with:', style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${selectedPaymentMethod.icon} ${selectedPaymentMethod.displayLabel}',
                    style: AppTextStyles.bodyMd,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'No saved payment method. You can still enter card details at checkout.',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: cart.isCheckoutLoading
                  ? null
                  : () async {
                      final scaffold = ScaffoldMessenger.of(context);
                      final profile = context.read<ProfileViewModel>().profile;
                      final paymentMethodId = profile?.defaultPaymentMethodId ??
                          (profile?.paymentMethods.isNotEmpty == true
                              ? profile!.paymentMethods.first.id
                              : null);

                      final paymentSuccess = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentScreen(
                            amount: cart.subtotal + cart.deliveryFee,
                          ),
                        ),
                      );

                      if (paymentSuccess != true) {
                        if (!context.mounted) return;
                        scaffold.showSnackBar(
                          const SnackBar(
                            content: Text('Payment was not completed. Please try again.'),
                          ),
                        );
                        return;
                      }

                      final success = await cart.placeOrder(
                        paymentMethodId: paymentMethodId,
                      );
                      if (!context.mounted) return;
                      if (success) {
                        _showCheckoutSuccess(context);
                      } else {
                        final message = cart.checkoutErrorMessage ??
                            'Order failed. Please try again.';
                        scaffold.showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.full),
              ),
              child: cart.isCheckoutLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text('Place Order • ${cart.totalLabel}',
                      style: AppTextStyles.button.copyWith(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutSuccess(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('Order Placed!', style: AppTextStyles.h2),
            const SizedBox(height: 8),
            Text(
              'Your order is being confirmed.\nEstimated delivery: 25–35 min',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Provider.of<CartViewModel>(context, listen: false).clearCart();
                  Navigator.pop(sheetContext);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.full),
                ),
                child: Text('Back to Home', style: AppTextStyles.button.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool highlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = bold ? AppTextStyles.h4 : AppTextStyles.bodyMd;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: style.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: style.copyWith(
            color: highlight ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// EmptyCart
// ─────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛒', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Your cart is empty', style: AppTextStyles.h2),
          const SizedBox(height: 8),
          Text(
            'Add items from a restaurant to get started',
            style:
                AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.full),
            ),
            child: Text('Browse Restaurants',
                style: AppTextStyles.button.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}