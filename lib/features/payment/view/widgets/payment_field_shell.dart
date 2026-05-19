import 'package:flutter/material.dart';
import 'package:food_delivery/core/theme/app_theme.dart';

/// إطار حول حقل Stripe CardField.
class PaymentFieldShell extends StatelessWidget {
  final Widget child;

  const PaymentFieldShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}