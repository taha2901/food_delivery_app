import 'package:flutter/material.dart';
import 'package:food_delivery/core/theme/app_theme.dart';

class PaymentCardPreview extends StatelessWidget {
  final String number;
  final String expiry;
  final String holder;
  final String? brand;

  const PaymentCardPreview({
    super.key,
    required this.number,
    required this.expiry,
    required this.holder,
    this.brand,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: AppRadius.lg,
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.75),
            Colors.deepPurple.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decoration circles
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: chip + brand
                Row(
                  children: [
                    // Chip
                    Container(
                      width: 36,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.amber.shade300,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: CustomPaint(painter: _ChipPainter()),
                    ),
                    const Spacer(),
                    if (brand != null)
                      _BrandBadge(brand: brand!),
                  ],
                ),
                const Spacer(),

                // Card number
                Text(
                  number,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 17,
                    letterSpacing: 2,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // Holder + Expiry
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARD HOLDER',
                          style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                              letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          holder,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'EXPIRES',
                          style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                              letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          expiry,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  final String brand;
  const _BrandBadge({required this.brand});

  @override
  Widget build(BuildContext context) {
    if (brand == 'visa') {
      return _brandText('VISA', Colors.white, FontWeight.w800, 16);
    }
    if (brand == 'mastercard') {
      return _mastercardLogo();
    }
    if (brand == 'amex') {
      return _brandText('AMEX', Colors.white, FontWeight.w700, 13);
    }
    return const SizedBox.shrink();
  }

  Widget _brandText(
      String text, Color color, FontWeight weight, double size) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontWeight: weight,
        fontSize: size,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _mastercardLogo() {
    return SizedBox(
      width: 42,
      height: 26,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: 0.85),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the little lines on the chip to make it look realistic
class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.shade600
      ..strokeWidth = 1;

    // Horizontal lines
    canvas.drawLine(Offset(0, size.height * 0.4),
        Offset(size.width, size.height * 0.4), paint);
    canvas.drawLine(Offset(0, size.height * 0.6),
        Offset(size.width, size.height * 0.6), paint);

    // Vertical center line
    canvas.drawLine(Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}