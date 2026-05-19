// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:food_delivery/core/theme/app_theme.dart';
// import 'package:food_delivery/features/payment/view/widgets/payment_card_preview.dart';
// import 'package:food_delivery/features/payment/view/widgets/payment_trust_badges.dart';

// // ─────────────────────────────────────────────────────────────────────────────
// // Formatters
// // ─────────────────────────────────────────────────────────────────────────────

// /// Groups digits into blocks of 4: "4242424242424242" → "4242 4242 4242 4242"
// class _CardNumberFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//       TextEditingValue old, TextEditingValue next) {
//     // Only keep digits
//     final digits =
//         next.text.replaceAll(RegExp(r'\D'), '').substring(0, next.text.replaceAll(RegExp(r'\D'), '').length.clamp(0, 16));
//     final buf = StringBuffer();
//     for (var i = 0; i < digits.length; i++) {
//       if (i > 0 && i % 4 == 0) buf.write(' ');
//       buf.write(digits[i]);
//     }
//     final out = buf.toString();
//     return TextEditingValue(
//       text: out,
//       selection: TextSelection.collapsed(offset: out.length),
//     );
//   }
// }

// /// Inserts '/' after the 2nd digit: "1" → "1", "12" → "12", "123" → "12/3", "1227" → "12/27"
// /// NOTE: This formatter does NOT have FilteringTextInputFormatter before it —
// /// it handles non-digit stripping itself so the slash it inserts isn't removed.
// class _ExpiryFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//       TextEditingValue old, TextEditingValue next) {
//     // Strip everything that's not a digit
//     final digits = next.text.replaceAll(RegExp(r'\D'), '');
//     final capped = digits.substring(0, digits.length.clamp(0, 4));

//     String out;
//     if (capped.length <= 2) {
//       out = capped;
//     } else {
//       out = '${capped.substring(0, 2)}/${capped.substring(2)}';
//     }

//     return TextEditingValue(
//       text: out,
//       selection: TextSelection.collapsed(offset: out.length),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Form widget
// // ─────────────────────────────────────────────────────────────────────────────

// class PaymentStripeCardForm extends StatefulWidget {
//   final ValueChanged<bool> onCardCompleteChanged;
//   final bool saveCard;
//   final ValueChanged<bool> onSaveCardChanged;
//   final ValueChanged<String?> onCardLast4Changed;
//   final ValueChanged<String> onCardHolderNameChanged;

//   const PaymentStripeCardForm({
//     super.key,
//     required this.onCardCompleteChanged,
//     required this.saveCard,
//     required this.onSaveCardChanged,
//     required this.onCardLast4Changed,
//     required this.onCardHolderNameChanged,
//   });

//   @override
//   State<PaymentStripeCardForm> createState() => PaymentStripeCardFormState();
// }

// class PaymentStripeCardFormState extends State<PaymentStripeCardForm> {
//   // Controllers
//   final _holderCtrl = TextEditingController();
//   final _numberCtrl = TextEditingController();
//   final _expiryCtrl = TextEditingController();
//   final _cvcCtrl    = TextEditingController();

//   // Focus nodes — used to auto-advance between fields
//   final _holderFocus = FocusNode();
//   final _numberFocus = FocusNode();
//   final _expiryFocus = FocusNode();
//   final _cvcFocus    = FocusNode();

//   // Live preview values shown on the card graphic
//   String _previewNumber = '•••• •••• •••• ••••';
//   String _previewExpiry = 'MM/YY';
//   String _previewHolder = 'YOUR NAME';
//   String? _brand; // 'visa' | 'mastercard' | 'amex' | null

//   @override
//   void initState() {
//     super.initState();

//     // Update preview + re-check completion on every keystroke
//     _holderCtrl.addListener(_onFieldChanged);
//     _numberCtrl.addListener(_onFieldChanged);
//     _expiryCtrl.addListener(_onFieldChanged);
//     _cvcCtrl.addListener(_onFieldChanged);
//   }

//   @override
//   void dispose() {
//     _holderCtrl.dispose();
//     _numberCtrl.dispose();
//     _expiryCtrl.dispose();
//     _cvcCtrl.dispose();
//     _holderFocus.dispose();
//     _numberFocus.dispose();
//     _expiryFocus.dispose();
//     _cvcFocus.dispose();
//     super.dispose();
//   }

//   // ── Single listener for all fields ─────────────────────────────────────────

//   void _onFieldChanged() {
//     // — Update card preview —
//     final rawDigits = _numberCtrl.text.replaceAll(RegExp(r'\D'), '');
//     setState(() {
//       // Holder
//       final h = _holderCtrl.text.trim();
//       _previewHolder = h.isEmpty ? 'YOUR NAME' : h.toUpperCase();

//       // Number
//       _previewNumber = rawDigits.length >= 4
//           ? '•••• •••• •••• ${rawDigits.substring(rawDigits.length - 4)}'
//           : '•••• •••• •••• ••••';

//       // Expiry
//       _previewExpiry =
//           _expiryCtrl.text.isEmpty ? 'MM/YY' : _expiryCtrl.text;

//       // Brand detection
//       _brand = rawDigits.startsWith('4')
//           ? 'visa'
//           : rawDigits.startsWith('5')
//               ? 'mastercard'
//               : rawDigits.startsWith('3')
//                   ? 'amex'
//                   : null;
//     });

//     // Notify parent of last4
//     widget.onCardLast4Changed(
//       rawDigits.length >= 4
//           ? rawDigits.substring(rawDigits.length - 4)
//           : null,
//     );
//     widget.onCardHolderNameChanged(_holderCtrl.text.trim());

//     // — Check completion —
//     final complete = _isComplete();
//     debugPrint('PaymentStripeCardForm:onFieldChanged -> complete=$complete, digits=${rawDigits.length}, expiry=${_expiryCtrl.text}, cvc=${_cvcCtrl.text.length}');
//     widget.onCardCompleteChanged(complete);
//   }

//   // ── Completion check ────────────────────────────────────────────────────────

//   bool _isComplete() {
//     final holderOk  = _holderCtrl.text.trim().isNotEmpty;
//     final numberOk  = _numberCtrl.text.replaceAll(RegExp(r'\D'), '').length == 16;
//     final expiryOk  = _isExpiryValid(_expiryCtrl.text);
//     final cvcOk     = _cvcCtrl.text.replaceAll(RegExp(r'\D'), '').length >= 3;
//     return holderOk && numberOk && expiryOk && cvcOk;
//   }

//   /// Public accessor so parent can query completeness at tap-time.
//   bool isComplete() => _isComplete();

//   /// Returns diagnostic info useful for debugging completeness.
//   Map<String, dynamic> diagnostics() {
//     final rawDigits = _numberCtrl.text.replaceAll(RegExp(r'\D'), '');
//     final cvc = _cvcCtrl.text.replaceAll(RegExp(r'\D'), '');
//     return {
//       'holderOk': _holderCtrl.text.trim().isNotEmpty,
//       'numberLength': rawDigits.length,
//       'expiryText': _expiryCtrl.text,
//       'expiryOk': _isExpiryValid(_expiryCtrl.text),
//       'cvcLength': cvc.length,
//       'isComplete': _isComplete(),
//     };
//   }

//   bool _isExpiryValid(String text) {
//     // text is "MM/YY" (produced by _ExpiryFormatter)
//     final digits = text.replaceAll(RegExp(r'\D'), '');
//     if (digits.length != 4) return false;
//     final mm = int.tryParse(digits.substring(0, 2));
//     final yy = int.tryParse(digits.substring(2, 4));
//     if (mm == null || yy == null || mm < 1 || mm > 12) return false;
//     final now = DateTime.now();
//     // Valid if expiry month >= current month
//     final fullYear = 2000 + yy;
//     return fullYear > now.year ||
//         (fullYear == now.year && mm >= now.month);
//   }

//   // ── Build ───────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Card preview graphic
//         PaymentCardPreview(
//           number: _previewNumber,
//           expiry: _previewExpiry,
//           holder: _previewHolder,
//           brand: _brand,
//         ),
//         const SizedBox(height: 28),

//         // Section header
//         Row(
//           children: [
//             const Icon(Icons.lock_outline_rounded,
//                 size: 16, color: AppColors.primary),
//             const SizedBox(width: 6),
//             Text('Card Details', style: AppTextStyles.h4),
//             const Spacer(),
//             _SslBadge(),
//           ],
//         ),
//         const SizedBox(height: 16),

//         // ── Card Holder ─────────────────────────────────────
//         TextField(
//           controller: _holderCtrl,
//           focusNode: _holderFocus,
//           textCapitalization: TextCapitalization.words,
//           textInputAction: TextInputAction.next,
//           onSubmitted: (_) => _numberFocus.requestFocus(),
//           decoration: const InputDecoration(
//             labelText: 'Card Holder Name',
//             hintText: 'Name on card',
//             prefixIcon: Icon(Icons.person_outline_rounded),
//           ),
//         ),
//         const SizedBox(height: 14),

//         // ── Card Number ─────────────────────────────────────
//         TextField(
//           controller: _numberCtrl,
//           focusNode: _numberFocus,
//           keyboardType: TextInputType.number,
//           textInputAction: TextInputAction.next,
//           onSubmitted: (_) => _expiryFocus.requestFocus(),
//           // Only CardNumberFormatter — handles digit-only stripping itself
//           inputFormatters: [_CardNumberFormatter()],
//           decoration: InputDecoration(
//             labelText: 'Card Number',
//             hintText: '1234 5678 9012 3456',
//             prefixIcon: const Icon(Icons.credit_card_rounded),
//             suffixIcon: _brand != null
//                 ? Padding(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 12, vertical: 14),
//                     child: Text(
//                       _brand!.toUpperCase(),
//                       style: AppTextStyles.label
//                           .copyWith(color: AppColors.primary),
//                     ),
//                   )
//                 : null,
//           ),
//         ),
//         // Inline validation hint
//         Builder(builder: (ctx) {
//           final digits = _numberCtrl.text.replaceAll(RegExp(r'\D'), '');
//           if (digits.isNotEmpty && digits.length != 16) {
//             return Padding(
//               padding: const EdgeInsets.only(top: 6.0),
//               child: Text('Enter 16 digit card number', style: AppTextStyles.caption.copyWith(color: Colors.red)),
//             );
//           }
//           return const SizedBox.shrink();
//         }),
//         const SizedBox(height: 14),

//         // ── Expiry + CVC ────────────────────────────────────
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: TextField(
//                 controller: _expiryCtrl,
//                 focusNode: _expiryFocus,
//                 keyboardType: TextInputType.number,
//                 textInputAction: TextInputAction.next,
//                 onSubmitted: (_) => _cvcFocus.requestFocus(),
//                 // ExpiryFormatter handles digit stripping + slash insertion
//                 // NO FilteringTextInputFormatter before it!
//                 inputFormatters: [_ExpiryFormatter()],
//                 decoration: const InputDecoration(
//                   labelText: 'Expiry',
//                   hintText: 'MM/YY',
//                   prefixIcon:
//                       Icon(Icons.calendar_today_outlined, size: 18),
//                 ),
//               ),
//             ),
//             // expiry hint
//             Builder(builder: (ctx) {
//               final ex = _expiryCtrl.text;
//               if (ex.isNotEmpty && !_isExpiryValid(ex)) {
//                 return Padding(
//                   padding: const EdgeInsets.only(top: 6.0),
//                   child: Text('Enter a valid expiry (MM/YY)', style: AppTextStyles.caption.copyWith(color: Colors.red)),
//                 );
//               }
//               return const SizedBox.shrink();
//             }),
//             const SizedBox(width: 12),
//             Expanded(
//               child: TextField(
//                 controller: _cvcCtrl,
//                 focusNode: _cvcFocus,
//                 keyboardType: TextInputType.number,
//                 obscureText: true,
//                 textInputAction: TextInputAction.done,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(4),
//                 ],
//                 decoration: const InputDecoration(
//                   labelText: 'CVC',
//                   hintText: '•••',
//                   prefixIcon: Icon(Icons.shield_outlined, size: 18),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         // cvc hint
//         Builder(builder: (ctx) {
//           final cvc = _cvcCtrl.text.replaceAll(RegExp(r'\D'), '');
//           if (cvc.isNotEmpty && cvc.length < 3) {
//             return Padding(
//               padding: const EdgeInsets.only(top: 6.0),
//               child: Text('Enter 3-4 digit CVC', style: AppTextStyles.caption.copyWith(color: Colors.red)),
//             );
//           }
//           return const SizedBox.shrink();
//         }),
//         const SizedBox(height: 20),

//         // ── Save Card toggle ────────────────────────────────
//         Container(
//           padding: const EdgeInsets.all(14),
//           decoration: BoxDecoration(
//             color: AppColors.primary.withValues(alpha: 0.05),
//             borderRadius: AppRadius.md,
//             border: Border.all(
//                 color: AppColors.primary.withValues(alpha: 0.15)),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   color: AppColors.primary.withValues(alpha: 0.1),
//                   borderRadius: AppRadius.sm,
//                 ),
//                 child: const Icon(Icons.bookmark_outline_rounded,
//                     size: 18, color: AppColors.primary),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Save card for later',
//                         style: AppTextStyles.label),
//                     Text(
//                       'Secured via Stripe Vault',
//                       style: AppTextStyles.bodySm
//                           .copyWith(color: AppColors.textHint),
//                     ),
//                   ],
//                 ),
//               ),
//               Switch(
//                 value: widget.saveCard,
//                 onChanged: widget.onSaveCardChanged,
//                 activeColor: AppColors.primary,
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),

//         const PaymentTrustBadgesRow(),
//       ],
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────

// class _SslBadge extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: AppColors.success.withValues(alpha: 0.1),
//         borderRadius: AppRadius.sm,
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(Icons.security_rounded,
//               size: 12, color: AppColors.success),
//           const SizedBox(width: 4),
//           Text(
//             'SSL Secured',
//             style: AppTextStyles.label.copyWith(
//               color: AppColors.success,
//               fontSize: 10,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/features/payment/view/widgets/payment_card_preview.dart';
import 'package:food_delivery/features/payment/view/widgets/payment_field_shell.dart';
import 'package:food_delivery/features/payment/view/widgets/payment_trust_badges.dart';
 
/// فورم حامل الكارت + `CardField` من Stripe + خيار الحفظ.
class PaymentStripeCardForm extends StatefulWidget {
  final ValueChanged<bool> onCardCompleteChanged;
  final bool saveCard;
  final ValueChanged<bool> onSaveCardChanged;
  final ValueChanged<String?> onCardLast4Changed;
  final ValueChanged<String> onCardHolderNameChanged;
 
  const PaymentStripeCardForm({
    super.key,
    required this.onCardCompleteChanged,
    required this.saveCard,
    required this.onSaveCardChanged,
    required this.onCardLast4Changed,
    required this.onCardHolderNameChanged,
  });
 
  @override
  State<PaymentStripeCardForm> createState() => _PaymentStripeCardFormState();
}
 
class _PaymentStripeCardFormState extends State<PaymentStripeCardForm> {
  String _displayNumber = '•••• •••• •••• ••••';
  String _displayExpiry = 'MM / YY';
  String _displayHolder = 'YOUR NAME';
  late final TextEditingController _holderController;
 
  @override
  void initState() {
    super.initState();
    _holderController = TextEditingController();
    _holderController.addListener(() {
      setState(() {
        _displayHolder = _holderController.text.isEmpty
            ? 'YOUR NAME'
            : _holderController.text.toUpperCase();
      });
      widget.onCardHolderNameChanged(_holderController.text.trim());
    });
  }
 
  @override
  void dispose() {
    _holderController.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card preview graphic
        PaymentCardPreview(
          number: _displayNumber,
          expiry: _displayExpiry,
          holder: _displayHolder,
        ),
        const SizedBox(height: 28),
 
        // Section header
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded,
                size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('Card Details', style: AppTextStyles.h4),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: AppRadius.sm,
              ),
              child: Row(
                children: [
                  const Icon(Icons.security_rounded,
                      size: 12, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    'SSL Secured',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.success,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
 
        // Card Holder Name
        TextField(
          controller: _holderController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Card Holder',
            hintText: 'Name on card',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 20),
 
        // ✅ Stripe CardField — هو اللي بيتحقق من صحة البيانات فعلياً
        PaymentFieldShell(
          child: SizedBox(
            height: 54,
            child: CardField(
              onCardChanged: (details) {
                final complete = details?.complete ?? false;
                setState(() {
                  _displayNumber = details?.last4 != null
                      ? '•••• •••• •••• ${details!.last4}'
                      : '•••• •••• •••• ••••';
 
                  if (details?.expiryMonth != null &&
                      details?.expiryYear != null) {
                    final month =
                        details!.expiryMonth!.toString().padLeft(2, '0');
                    final year = details.expiryYear!.toString();
                    _displayExpiry = year.length == 4
                        ? '$month / ${year.substring(year.length - 2)}'
                        : '$month / $year';
                  } else {
                    _displayExpiry = 'MM / YY';
                  }
                });
 
                widget.onCardLast4Changed(details?.last4);
                widget.onCardCompleteChanged(complete);
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
 
        // Save Card toggle
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: AppRadius.md,
            border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.sm,
                ),
                child: const Icon(Icons.bookmark_outline_rounded,
                    size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Save card for later', style: AppTextStyles.label),
                    Text(
                      'Secured via Stripe Vault',
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textHint),
                    ),
                  ],
                ),
              ),
              Switch(
                value: widget.saveCard,
                onChanged: widget.onSaveCardChanged,
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
 
        const PaymentTrustBadgesRow(),
      ],
    );
  }
}
 