// import 'package:flutter/material.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'package:provider/provider.dart';
// import 'package:food_delivery/core/app_config.dart';
// import 'package:food_delivery/core/theme/app_theme.dart';
// import 'package:food_delivery/data/models/restaurant_models.dart' as models;
// import 'package:food_delivery/features/home/profile/viewmodel/profile_viewmodel.dart';
// import 'package:food_delivery/features/payment/data/repo/repo.dart';
// import 'package:food_delivery/features/payment/view/widgets/payment_stripe_card_form.dart';

// class PaymentScreen extends StatefulWidget {
//   const PaymentScreen({super.key, this.amount});
//   final double? amount;

//   @override
//   State<PaymentScreen> createState() => _PaymentScreenState();
// }

// class _PaymentScreenState extends State<PaymentScreen> {
//   bool _cardComplete = false;
//   bool _saveCard     = true;
//   bool _isProcessing = false;
//   String? _cardLast4;
//   String _cardHolderName = '';

//   String get _amountLabel =>
//       widget.amount != null ? '\$${widget.amount!.toStringAsFixed(2)}' : '';

//   String get _buttonLabel {
//     if (!kEnableStripe) return 'Continue (Preview)';
//     if (widget.amount != null) return 'Pay $_amountLabel';
//     return _saveCard ? 'Save Card' : 'Continue';
//   }

//   /// Active whenever all card fields are valid — regardless of kEnableStripe.
//   bool get _canPay => _cardComplete && !_isProcessing;

//   // ── Payment ────────────────────────────────────────────────────────────────

//   Future<String> _ensureCustomer(
//       ProfileViewModel vm, models.UserProfile profile) async {
//     if (profile.stripeCustomerId?.isNotEmpty == true) {
//       return profile.stripeCustomerId!;
//     }
//     final id = await PaymentRepository()
//         .createCustomer(email: profile.email, name: profile.name);
//     await vm.saveProfile(profile.copyWith(stripeCustomerId: id));
//     return id;
//   }

//   Future<void> _processPayment() async {
//     if (!_cardComplete) {
//       _snack('Card details not complete');
//       return;
//     }

//     setState(() => _isProcessing = true);

//     // ── Preview / demo mode — no real Stripe call ──
//     if (!kEnableStripe) {
//       await Future.delayed(const Duration(milliseconds: 700));
//       if (!mounted) return;
//       setState(() => _isProcessing = false);
//       Navigator.pop(context, true);
//       return;
//     }

//     // ── Real Stripe flow ───────────────────────────
//     final vm      = context.read<ProfileViewModel>();
//     final profile = vm.profile;
//     if (profile == null) {
//       _snack('Profile not loaded. Please try again.');
//       setState(() => _isProcessing = false);
//       return;
//     }

//     try {
//       final method = await Stripe.instance.createPaymentMethod(
//         params: PaymentMethodParams.card(
//           paymentMethodData: PaymentMethodData(
//             billingDetails: BillingDetails(
//               name: _cardHolderName.isNotEmpty ? _cardHolderName : profile.name,
//               email: profile.email.isNotEmpty ? profile.email : null,
//             ),
//           ),
//         ),
//       );

//       final pmId = method.id;
//       if (pmId.isEmpty) throw StateError('Could not create payment method.');

//       String? customerId;
//       if (_saveCard) {
//         customerId = await _ensureCustomer(vm, profile);
//         await PaymentRepository().attachPaymentMethod(
//             paymentMethodId: pmId, customerId: customerId);
//       }

//       if (widget.amount != null) {
//         final res = await PaymentRepository().createPaymentIntent(
//           amountInCents: (widget.amount! * 100).toInt(),
//           customerId: customerId,
//           paymentMethodId: pmId,
//           confirm: true,
//           offSession: _saveCard,
//           setupFutureUsage: _saveCard,
//         );
//         if ((res['status'] as String?) != 'succeeded') {
//           throw StateError('Payment not completed. Status: ${res['status']}');
//         }
//       }

//       if (_saveCard) {
//         await vm.addOrUpdatePaymentMethod(
//           models.PaymentMethod(
//               id: pmId,
//               type: models.PaymentMethodType.card,
//               label: 'Credit Card',
//               last4: _cardLast4),
//           setAsDefault: true,
//         );
//       }

//       if (!mounted) return;
//       Navigator.pop(context, true);
//     } on StripeException catch (e) {
//       if (!mounted) return;
//       _snack(e.error.localizedMessage ?? 'Payment failed.');
//     } catch (e) {
//       if (!mounted) return;
//       _snack('Payment failed: $e');
//     } finally {
//       if (mounted) setState(() => _isProcessing = false);
//     }
//   }

//   void _snack(String msg) =>
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text(msg)));

//   // ── UI ─────────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         elevation: 0,
//         title: Text(
//           widget.amount != null ? 'Checkout' : 'Add Payment Method',
//           style: AppTextStyles.h3,
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => Navigator.pop(context, false),
//         ),
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(AppSpacing.pagePadding),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (widget.amount != null) ...[
//                       _AmountBanner(label: _amountLabel),
//                       const SizedBox(height: 24),
//                     ],
//                     if (!kEnableStripe) ...[
//                       _PreviewBanner(),
//                       const SizedBox(height: 20),
//                     ],
//                     PaymentStripeCardForm(
//                       onCardCompleteChanged: (v) =>
//                           setState(() => _cardComplete = v),
//                       saveCard: _saveCard,
//                       onSaveCardChanged: (v) =>
//                           setState(() => _saveCard = v),
//                       onCardLast4Changed: (v) => _cardLast4 = v,
//                       onCardHolderNameChanged: (v) => _cardHolderName = v,
//                     ),
//                     const SizedBox(height: 24),
//                   ],
//                 ),
//               ),
//             ),
//             _PayButton(
//               label: _buttonLabel,
//               enabled: _canPay,
//               loading: _isProcessing,
//               onTap: _processPayment,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── Sub-widgets ──────────────────────────────────────────────────────────────

// class _AmountBanner extends StatelessWidget {
//   final String label;
//   const _AmountBanner({required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [AppColors.primary, Color(0xFFFF7043)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: AppRadius.md,
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.shopping_bag_outlined,
//               color: Colors.white, size: 22),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('Order Total',
//                     style: AppTextStyles.bodySm
//                         .copyWith(color: Colors.white70)),
//                 Text(label,
//                     style:
//                         AppTextStyles.h2.copyWith(color: Colors.white)),
//               ],
//             ),
//           ),
//           const Icon(Icons.lock_rounded,
//               color: Colors.white54, size: 18),
//         ],
//       ),
//     );
//   }
// }

// class _PreviewBanner extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppColors.warning.withValues(alpha: 0.1),
//         borderRadius: AppRadius.md,
//         border: Border.all(
//             color: AppColors.warning.withValues(alpha: 0.4)),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.info_outline_rounded,
//               color: AppColors.warning, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Stripe is in preview mode — no real charge will occur.',
//               style: AppTextStyles.bodySm
//                   .copyWith(color: AppColors.warning),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _PayButton extends StatelessWidget {
//   final String label;
//   final bool enabled;
//   final bool loading;
//   final VoidCallback onTap;

//   const _PayButton({
//     required this.label,
//     required this.enabled,
//     required this.loading,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.fromLTRB(
//           20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         border: const Border(
//             top: BorderSide(color: AppColors.divider, width: 0.5)),
//         boxShadow: AppShadows.card,
//       ),
//       child: SizedBox(
//         width: double.infinity,
//         height: 52,
//         child: ElevatedButton(
//           onPressed: enabled ? onTap : null,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.primary,
//             foregroundColor: Colors.white,
//             disabledBackgroundColor:
//                 AppColors.primary.withValues(alpha: 0.35),
//             disabledForegroundColor: Colors.white70,
//             elevation: 0,
//             shape: const RoundedRectangleBorder(
//                 borderRadius: AppRadius.full),
//           ),
//           child: loading
//               ? const SizedBox(
//                   width: 22,
//                   height: 22,
//                   child: CircularProgressIndicator(
//                       strokeWidth: 2.5, color: Colors.white),
//                 )
//               : Text(label,
//                   style: AppTextStyles.button
//                       .copyWith(color: Colors.white)),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_delivery/core/app_config.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/features/payment/data/repo/repo.dart';
import 'package:food_delivery/features/payment/view/widgets/payment_stripe_card_form.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, this.amount});
  final double? amount;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _cardComplete = false;
  bool _saveCard     = true;
  bool _isProcessing = false;
  String? _cardLast4;
  String _cardHolderName = '';

  String get _amountLabel =>
      widget.amount != null ? '\$${widget.amount!.toStringAsFixed(2)}' : '';

  String get _buttonLabel {
    if (!kEnableStripe) return 'Continue (Preview)';
    if (widget.amount != null) return 'Pay $_amountLabel';
    return _saveCard ? 'Save Card' : 'Continue';
  }

  bool get _canPay => _cardComplete && !_isProcessing;

  // ── Payment ────────────────────────────────────────────────────────────────

  Future<void> _processPayment() async {
    if (!_cardComplete) {
      _snack('Card details not complete');
      return;
    }

    setState(() => _isProcessing = true);

    // ── Preview / demo mode ──
    if (!kEnableStripe) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() => _isProcessing = false);
      Navigator.pop(context, true);
      return;
    }

    // ── Real Stripe flow (زي القديم بالظبط) ──
    try {
      // Step 1: اعمل PaymentIntent وجيب client_secret
      final clientSecret = await PaymentRepository().createPaymentIntent(
        amountInCents: (widget.amount! * 100).toInt(),
      );

      // Step 2: Stripe SDK هو اللي يعمل الـ confirm
      final result = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: _cardHolderName.isNotEmpty ? _cardHolderName : null,
            ),
          ),
        ),
      );

      if (!mounted) return;

      if (result.status == PaymentIntentsStatus.Succeeded) {
        Navigator.pop(context, true);
      } else {
        _snack('Payment failed. Status: ${result.status.name}');
      }
    } on StripeException catch (e) {
      if (!mounted) return;
      _snack(e.error.localizedMessage ?? 'Payment failed.');
    } catch (e) {
      if (!mounted) return;
      _snack('Payment failed: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          widget.amount != null ? 'Checkout' : 'Add Payment Method',
          style: AppTextStyles.h3,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.amount != null) ...[
                      _AmountBanner(label: _amountLabel),
                      const SizedBox(height: 24),
                    ],
                    if (!kEnableStripe) ...[
                      _PreviewBanner(),
                      const SizedBox(height: 20),
                    ],
                    PaymentStripeCardForm(
                      onCardCompleteChanged: (v) =>
                          setState(() => _cardComplete = v),
                      saveCard: _saveCard,
                      onSaveCardChanged: (v) =>
                          setState(() => _saveCard = v),
                      onCardLast4Changed: (v) => _cardLast4 = v,
                      onCardHolderNameChanged: (v) => _cardHolderName = v,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _PayButton(
              label: _buttonLabel,
              enabled: _canPay,
              loading: _isProcessing,
              onTap: _processPayment,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _AmountBanner extends StatelessWidget {
  final String label;
  const _AmountBanner({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFFFF7043)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.md,
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_bag_outlined,
              color: Colors.white, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order Total',
                    style: AppTextStyles.bodySm
                        .copyWith(color: Colors.white70)),
                Text(label,
                    style: AppTextStyles.h2.copyWith(color: Colors.white)),
              ],
            ),
          ),
          const Icon(Icons.lock_rounded, color: Colors.white54, size: 18),
        ],
      ),
    );
  }
}

class _PreviewBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Stripe is in preview mode — no real charge will occur.',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;

  const _PayButton({
    required this.label,
    required this.enabled,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
            top: BorderSide(color: AppColors.divider, width: 0.5)),
        boxShadow: AppShadows.card,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: enabled ? onTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor:
                AppColors.primary.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white70,
            elevation: 0,
            shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.full),
          ),
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : Text(label,
                  style: AppTextStyles.button.copyWith(color: Colors.white)),
        ),
      ),
    );
  }
}