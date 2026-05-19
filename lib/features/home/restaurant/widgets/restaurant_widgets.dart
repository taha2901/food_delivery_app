import 'package:flutter/material.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';

// ─────────────────────────────────────────────
// RestaurantHeroHeader
// ─────────────────────────────────────────────
class RestaurantHeroHeader extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String cuisineType;
  final double rating;
  final int reviewCount;
  final String deliveryTimeLabel;
  final String deliveryFeeLabel;
  final String distanceLabel;
  final bool isOpen;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBack;

  const RestaurantHeroHeader({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.cuisineType,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTimeLabel,
    required this.deliveryFeeLabel,
    required this.distanceLabel,
    required this.isOpen,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero image
        Stack(
          children: [
            AppNetworkImage(
              url: imageUrl,
              width: double.infinity,
              height: 220,
              borderRadius: BorderRadius.zero,
            ),
            if (!isOpen) const Positioned.fill(child: ClosedOverlay()),
            // Back button
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              child: _CircleIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: onBack,
              ),
            ),
            // Favorite
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 16,
              child: FavoriteButton(
                isFavorite: isFavorite,
                onTap: onFavoriteTap,
              ),
            ),
          ],
        ),
        // Info card
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(name, style: AppTextStyles.h2),
                  ),
                  RatingBadge(rating: rating),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                cuisineType,
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                '${reviewCount.toString()} reviews',
                style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
              ),
              const SizedBox(height: 12),
              DeliveryInfoRow(
                timeLabel: deliveryTimeLabel,
                feeLabel: deliveryFeeLabel,
                distanceLabel: distanceLabel,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: AppShadows.card,
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MenuCategoryTabBar
// ─────────────────────────────────────────────
class MenuCategoryTabBar extends StatefulWidget {
  final List<String> categoryNames;
  final List<String> categoryIds;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const MenuCategoryTabBar({
    super.key,
    required this.categoryNames,
    required this.categoryIds,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  State<MenuCategoryTabBar> createState() => _MenuCategoryTabBarState();
}

class _MenuCategoryTabBarState extends State<MenuCategoryTabBar> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: widget.categoryIds.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final id = widget.categoryIds[i];
          final name = widget.categoryNames[i];
          final selected = id == widget.selectedId;
          return GestureDetector(
            onTap: () => widget.onSelected(id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: AppRadius.full,
                boxShadow: selected ? [] : AppShadows.card,
              ),
              child: Text(
                name,
                style: AppTextStyles.label.copyWith(
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MenuItemCard
// ─────────────────────────────────────────────
class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const MenuItemCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.md,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (item.isVeg)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.success),
                            borderRadius: AppRadius.xs,
                          ),
                          child: const Icon(Icons.circle,
                              color: AppColors.success, size: 8),
                        ),
                      if (item.isPopular)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.15),
                            borderRadius: AppRadius.xs,
                          ),
                          child: Text(
                            '🔥 Popular',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    style: AppTextStyles.h4.copyWith(
                      color: item.isAvailable
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (item.hasDiscount) ...[
                        Text(
                          '\$${item.price.toStringAsFixed(2)}',
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.textHint,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        item.priceLabel,
                        style: AppTextStyles.h4.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Image + counter
            Column(
              children: [
                Stack(
                  children: [
                    AppNetworkImage(
                      url: item.imageUrl,
                      width: 90,
                      height: 90,
                      borderRadius: AppRadius.md,
                    ),
                    if (!item.isAvailable)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: AppRadius.md,
                          child: Container(
                            color: Colors.white.withOpacity(0.6),
                            child: Center(
                              child: Text(
                                'Unavailable',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (item.isAvailable)
                  quantity == 0
                      ? GestureDetector(
                          onTap: onAdd,
                          child: Container(
                            width: 90,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: AppRadius.full,
                            ),
                            child: Center(
                              child: Text(
                                'Add',
                                style: AppTextStyles.label.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: 90,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.full,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              GestureDetector(
                                onTap: onRemove,
                                child: const Icon(Icons.remove_rounded,
                                    size: 16, color: AppColors.primary),
                              ),
                              Text(
                                '$quantity',
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              GestureDetector(
                                onTap: onAdd,
                                child: const Icon(Icons.add_rounded,
                                    size: 16, color: AppColors.primary),
                              ),
                            ],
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

// ─────────────────────────────────────────────
// CartBottomBar
// ─────────────────────────────────────────────
class CartBottomBar extends StatelessWidget {
  final int itemCount;
  final String totalLabel;
  final VoidCallback onViewCart;

  const CartBottomBar({
    super.key,
    required this.itemCount,
    required this.totalLabel,
    required this.onViewCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
        boxShadow: AppShadows.elevated,
      ),
      child: GestureDetector(
        onTap: onViewCart,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: AppRadius.full,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: AppRadius.full,
                ),
                child: Text(
                  '$itemCount',
                  style: AppTextStyles.label.copyWith(color: Colors.white),
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'View Cart',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Text(
                totalLabel,
                style: AppTextStyles.label.copyWith(color: Colors.white),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MenuItemShimmer
// ─────────────────────────────────────────────
class MenuItemShimmer extends StatelessWidget {
  const MenuItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(
                        width: 150, height: 14, borderRadius: AppRadius.xs),
                    const SizedBox(height: 8),
                    AppShimmer(
                        width: double.infinity,
                        height: 10,
                        borderRadius: AppRadius.xs),
                    const SizedBox(height: 4),
                    AppShimmer(
                        width: 200, height: 10, borderRadius: AppRadius.xs),
                    const SizedBox(height: 12),
                    AppShimmer(
                        width: 60, height: 16, borderRadius: AppRadius.xs),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppShimmer(
                  width: 90, height: 90, borderRadius: AppRadius.md),
            ],
          ),
        ),
      ),
    );
  }
}