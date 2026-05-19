import 'package:flutter/material.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';

// ─────────────────────────────────────────────
// HomeSearchBar
// ─────────────────────────────────────────────
class HomeSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilterTap;

  const HomeSearchBar({
    super.key,
    required this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.full,
              boxShadow: AppShadows.card,
            ),
            child: TextField(
              onChanged: onChanged,
              style: AppTextStyles.bodyMd,
              decoration: InputDecoration(
                hintText: 'Search restaurants or food...',
                hintStyle: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textHint,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onFilterTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadius.md,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// PromoBannerSlider
// ─────────────────────────────────────────────
class PromoBannerSlider extends StatelessWidget {
  final List<BannerModel> banners;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  const PromoBannerSlider({
    super.key,
    required this.banners,
    required this.currentIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            itemCount: banners.length,
            onPageChanged: onPageChanged,
            itemBuilder: (_, i) => _BannerCard(banner: banners[i]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == currentIndex ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == currentIndex
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.25),
                borderRadius: AppRadius.full,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  final BannerModel banner;

  const _BannerCard({required this.banner});

  Color get _bgColor {
    final hex = banner.backgroundColor.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: AppRadius.lg,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background image (right side)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 160,
            child: AppNetworkImage(url: banner.imageUrl, fit: BoxFit.cover),
          ),
          // Gradient overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_bgColor, _bgColor.withOpacity(0)],
                  stops: const [0.45, 1.0],
                ),
              ),
            ),
          ),
          // Text content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  banner.title,
                  style: AppTextStyles.h3.copyWith(color: Colors.white),
                  maxLines: 2,
                ),
                const SizedBox(height: 6),
                Text(
                  banner.subtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: AppRadius.full,
                    border: Border.all(color: Colors.white.withOpacity(0.4)),
                  ),
                  child: Text(
                    'Order Now',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CategoryTabBar
// ─────────────────────────────────────────────
class CategoryTabBar extends StatelessWidget {
  final List<CategoryModel> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CategoryTabBar({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected = cat.id == selectedId;
          return GestureDetector(
            onTap: () => onSelected(cat.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: AppRadius.full,
                boxShadow: isSelected ? [] : AppShadows.card,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    cat.name,
                    style: AppTextStyles.label.copyWith(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FeaturedRestaurantCard — horizontal scroll card
// ─────────────────────────────────────────────
class FeaturedRestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const FeaturedRestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: restaurant.isOpen ? onTap : null,
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.lg,
          boxShadow: AppShadows.card,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Stack(
                  children: [
                    AppNetworkImage(
                      url: restaurant.imageUrl,
                      width: 220,
                      height: 130,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    if (!restaurant.isOpen) const ClosedOverlay(),
                  ],
                ),
                // Info
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: AppTextStyles.h4,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        restaurant.cuisineType,
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          RatingBadge(rating: restaurant.rating, compact: true),
                          const SizedBox(width: 6),
                          Text(
                            '(${restaurant.reviewCount})',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textHint),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 3),
                          Text(restaurant.deliveryTimeLabel,
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.textSecondary)),
                          const SizedBox(width: 8),
                          Text(
                            restaurant.deliveryFeeLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: restaurant.deliveryFee == 0
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Favorite button
            Positioned(
              top: 10,
              right: 10,
              child: FavoriteButton(
                isFavorite: restaurant.isFavorite,
                onTap: onFavoriteTap,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// NearbyRestaurantCard — vertical list card
// ─────────────────────────────────────────────
class NearbyRestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const NearbyRestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: restaurant.isOpen ? onTap : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.lg,
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            // Image
            Stack(
              children: [
                AppNetworkImage(
                  url: restaurant.imageUrl,
                  width: 110,
                  height: 110,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
                if (!restaurant.isOpen)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Closed',
                        style: AppTextStyles.caption
                            .copyWith(color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            restaurant.name,
                            style: AppTextStyles.h4,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        FavoriteButton(
                          isFavorite: restaurant.isFavorite,
                          onTap: onFavoriteTap,
                          size: 28,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      restaurant.cuisineType,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    RatingBadge(rating: restaurant.rating),
                    const SizedBox(height: 8),
                    DeliveryInfoRow(
                      timeLabel: restaurant.deliveryTimeLabel,
                      feeLabel: restaurant.deliveryFeeLabel,
                      distanceLabel: restaurant.distanceLabel,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Shimmer skeletons for loading state
// ─────────────────────────────────────────────
class FeaturedRestaurantShimmer extends StatelessWidget {
  const FeaturedRestaurantShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (_, __) => Container(
          width: 220,
          margin: const EdgeInsets.only(right: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lg,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              AppShimmer(
                width: 220,
                height: 130,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(width: 130, height: 14, borderRadius: AppRadius.xs),
                    const SizedBox(height: 6),
                    AppShimmer(width: 90, height: 11, borderRadius: AppRadius.xs),
                    const SizedBox(height: 10),
                    AppShimmer(width: 70, height: 22, borderRadius: AppRadius.xs),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NearbyRestaurantShimmer extends StatelessWidget {
  const NearbyRestaurantShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 14),
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lg,
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              AppShimmer(
                width: 110,
                height: 110,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppShimmer(width: 120, height: 14, borderRadius: AppRadius.xs),
                    const SizedBox(height: 6),
                    AppShimmer(width: 80, height: 11, borderRadius: AppRadius.xs),
                    const SizedBox(height: 10),
                    AppShimmer(width: 60, height: 20, borderRadius: AppRadius.xs),
                    const SizedBox(height: 6),
                    AppShimmer(width: 140, height: 11, borderRadius: AppRadius.xs),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
