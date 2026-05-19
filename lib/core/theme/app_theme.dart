import 'package:flutter/material.dart';

class AppColors {
  // Primary brand
  static const primary = Color(0xFFFF5722);
  static const primaryLight = Color(0xFFFF8A65);
  static const primaryDark = Color(0xFFE64A19);

  // Neutrals
  static const background = Color(0xFFF8F7F5);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF3F2F0);

  // Text
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF757575);
  static const textHint = Color(0xFFBDBDBD);

  // Semantic
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFFC107);
  static const error = Color(0xFFE53935);

  // Others
  static const divider = Color(0xFFEEEEEE);
  static const shimmer = Color(0xFFE0E0E0);
  static const shimmerHighlight = Color(0xFFF5F5F5);
  static const shadow = Color(0x14000000);
  static const rating = Color(0xFFFFB300);
  // Aliases used by some imported UI files
  static const white = Color(0xFFFFFFFF);
  static const accent = primaryLight;
  // BoxShadow alias (kept here for compatibility)
  static const cardShadow = AppShadows.card;
}

class AppTextStyles {
  static const _base = TextStyle(
    fontFamily: 'SF Pro Display',
    color: AppColors.textPrimary,
  );

  static final h1 = _base.copyWith(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static final h2 = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  static final h3 = _base.copyWith(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.2);
  static final h4 = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  static final bodyLg = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w400, height: 1.5);
  static final bodyMd = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4);
  static final bodySm = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.3);
  static final caption = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.2);
  static final label = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w500);
  static final button = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2);
}

class AppRadius {
  static const xs = BorderRadius.all(Radius.circular(6));
  static const sm = BorderRadius.all(Radius.circular(10));
  static const md = BorderRadius.all(Radius.circular(14));
  static const lg = BorderRadius.all(Radius.circular(20));
  static const xl = BorderRadius.all(Radius.circular(28));
  static const full = BorderRadius.all(Radius.circular(999));
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const pagePadding = md;
}

class AppTypography {
  static final displayMedium = AppTextStyles.h1;
  static final bodyMedium = AppTextStyles.bodyMd;
  static final bodySmall = AppTextStyles.bodySm;
  static final labelSmall = AppTextStyles.caption;
  static final labelMedium = AppTextStyles.label;
  static final labelLarge = AppTextStyles.label;
  static final h2 = AppTextStyles.h2;
  static final h3 = AppTextStyles.h3;
  static final priceLarge = AppTextStyles.h1;
}

extension ColorWithValues on Color {
  Color withValues({double alpha = 1.0}) => withOpacity(alpha);
}

class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x06000000), blurRadius: 20, offset: Offset(0, 8)),
  ];
  static const elevated = [
    BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x08000000), blurRadius: 40, offset: Offset(0, 16)),
  ];
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      background: AppColors.background,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}
