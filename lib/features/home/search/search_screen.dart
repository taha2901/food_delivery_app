import 'package:flutter/material.dart';
import 'package:food_delivery/features/home/restaurant/restaurant_screen.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';
import 'viewmodel/search_viewmodel.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final SearchViewModel _vm;
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _vm = SearchViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _vm.init();
      // auto-focus keyboard when tab is opened
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _vm.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────
              _SearchHeader(
                controller: _searchController,
                focusNode: _focusNode,
                onChanged: _vm.onSearchChanged,
                onClear: () {
                  _searchController.clear();
                  _vm.clearSearch();
                },
              ),

              // ── Category chips ───────────────────────────
              Consumer<SearchViewModel>(
                builder: (_, vm, __) {
                  if (vm.categories.isEmpty) return const SizedBox.shrink();
                  return _CategoryChips(
                    categories: vm.categories,
                    selectedId: vm.selectedCategoryId,
                    onSelected: vm.onCategorySelected,
                  );
                },
              ),

              // ── Body ─────────────────────────────────────
              Expanded(
                child: Consumer<SearchViewModel>(
                  builder: (_, vm, __) {
                    if (vm.isIdle) return const _IdleState();
                    if (vm.isLoading) return const _SearchShimmer();
                    if (vm.hasError) return const _ErrorState();
                    if (vm.isEmpty) {
                      return _EmptyState(query: vm.query);
                    }
                    return _ResultsList(
                      results: vm.results,
                      query: vm.query,
                      onTap: (r) => _openRestaurant(context, r),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openRestaurant(BuildContext context, RestaurantModel restaurant) {
    _focusNode.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantScreen(restaurant: restaurant),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// _SearchHeader
// ─────────────────────────────────────────────
class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchHeader({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Search', style: AppTextStyles.h2),
          const SizedBox(height: 12),
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.full,
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(Icons.search_rounded,
                    color: AppColors.textSecondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    style: AppTextStyles.bodyMd,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Restaurants, cuisines, dishes...',
                      hintStyle: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textHint),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                // Clear button
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, value, __) {
                    if (value.text.isEmpty) return const SizedBox(width: 16);
                    return GestureDetector(
                      onTap: onClear,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(Icons.cancel_rounded,
                            color: AppColors.textHint, size: 18),
                      ),
                    );
                  },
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
// _CategoryChips — horizontal scrollable filters
// ─────────────────────────────────────────────
class _CategoryChips extends StatelessWidget {
  final List<CategoryModel> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const _CategoryChips({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final selected = cat.id == selectedId;
          return GestureDetector(
            onTap: () => onSelected(cat.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color:
                    selected ? AppColors.primary : AppColors.surface,
                borderRadius: AppRadius.full,
                boxShadow: selected ? [] : AppShadows.card,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(cat.emoji,
                      style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 5),
                  Text(
                    cat.name,
                    style: AppTextStyles.label.copyWith(
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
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
// _ResultsList
// ─────────────────────────────────────────────
class _ResultsList extends StatelessWidget {
  final List<RestaurantModel> results;
  final String query;
  final ValueChanged<RestaurantModel> onTap;

  const _ResultsList({
    required this.results,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _SearchResultCard(
        restaurant: results[i],
        query: query,
        onTap: () => onTap(results[i]),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// _SearchResultCard
// ─────────────────────────────────────────────
class _SearchResultCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final String query;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.restaurant,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.md,
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            // Image
            Stack(
              children: [
                AppNetworkImage(
                  url: restaurant.imageUrl,
                  width: 90,
                  height: 90,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                ),
                if (!restaurant.isOpen)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                      ),
                      child: Container(
                        color: Colors.black.withOpacity(0.45),
                        alignment: Alignment.center,
                        child: Text('Closed',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HighlightedText(
                      text: restaurant.name,
                      query: query,
                      style: AppTextStyles.h4,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      restaurant.cuisineType,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingBadge(
                            rating: restaurant.rating, compact: true),
                        const SizedBox(width: 8),
                        Icon(Icons.access_time_rounded,
                            size: 12,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          restaurant.deliveryTimeLabel,
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          restaurant.deliveryFeeLabel,
                          style: AppTextStyles.caption.copyWith(
                            color: restaurant.deliveryFee == 0
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// _HighlightedText — يلوّن الكلمة المبحوثة
// ─────────────────────────────────────────────
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;

  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: style);

    final lower = text.toLowerCase();
    final q = query.toLowerCase();
    final idx = lower.indexOf(q);

    if (idx < 0) return Text(text, style: style);

    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + q.length),
            style: style.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: text.substring(idx + q.length)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// States
// ─────────────────────────────────────────────
class _IdleState extends StatelessWidget {
  const _IdleState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Popular searches',
              style: AppTextStyles.h4
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              '🍔 Burger',
              '🍕 Pizza',
              '🍣 Sushi',
              '🍗 Chicken',
              '🥗 Healthy',
              '🍰 Desserts',
              '🛵 Free delivery',
              '⭐ Top rated',
            ]
                .map((tag) => _PopularChip(label: tag))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _PopularChip extends StatelessWidget {
  final String label;
  const _PopularChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.full,
        boxShadow: AppShadows.card,
      ),
      child: Text(label, style: AppTextStyles.label),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('No results for "$query"', style: AppTextStyles.h3,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Try a different keyword\nor browse by category',
            style: AppTextStyles.bodyMd
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😕', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('Something went wrong', style: AppTextStyles.h3),
        ],
      ),
    );
  }
}

class _SearchShimmer extends StatelessWidget {
  const _SearchShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: List.generate(
          4,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.md,
              ),
              child: Row(
                children: [
                  AppShimmer(
                      width: 90,
                      height: 90,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                      )),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppShimmer(
                            width: 140,
                            height: 14,
                            borderRadius: AppRadius.xs),
                        const SizedBox(height: 8),
                        AppShimmer(
                            width: 100,
                            height: 10,
                            borderRadius: AppRadius.xs),
                        const SizedBox(height: 8),
                        AppShimmer(
                            width: 180,
                            height: 10,
                            borderRadius: AppRadius.xs),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}