
// /// إجمالي المبلغ المرسل لـ Stripe `PaymentIntent` (بدون أي UI).
// /// يعاد استخدامه من أي شاشة دفع أو من تطبيق آخر يستورد نفس الـ checkout state.
//  /// إجمالي المبلغ المُرسل إلى مزود الدفع.
//  double checkoutGrandTotalForStripe({required double subtotal, double shipping = 10.0, double tax = 0.0}) {
//    return subtotal + shipping + tax;
//  }
