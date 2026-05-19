// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:food_delivery/core/theme/app_theme.dart';
// import 'package:food_delivery/data/models/home_models.dart';
// import 'package:food_delivery/presentation/home/viewmodel/cart_viewmodel.dart';
// import 'package:food_delivery/shared/widgets/shared_widgets.dart';
// import 'viewmodel/restaurant_viewmodel.dart';
// import 'widgets/restaurant_widgets.dart';

// class RestaurantScreen extends StatefulWidget {
//   final RestaurantModel restaurant;

//   const RestaurantScreen({super.key, required this.restaurant});

//   @override
//   State<RestaurantScreen> createState() => _RestaurantScreenState();
// }

// class _RestaurantScreenState extends State<RestaurantScreen> {
//   late final RestaurantViewModel _vm;

//   @override
//   void initState() {
//     super.initState();
//     _vm = RestaurantViewModel();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _vm.loadMenu(widget.restaurant.id);
//     });
//   }

//   @override
//   void dispose() {
//     _vm.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider.value(
//       value: _vm,
//       child: Consumer2<RestaurantViewModel, CartViewModel>(
//         builder: (context, vm, cart, _) {
//           return Scaffold(
//             backgroundColor: AppColors.background,
//             body: vm.hasError
//                 ? _ErrorView(
//                     onRetry: () => vm.loadMenu(widget.restaurant.id),
//                   )
//                 : CustomScrollView(
//                     slivers: [
//                       // ── Hero header ─────────────────────────
//                       SliverToBoxAdapter(
//                         child: RestaurantHeroHeader(
//                           imageUrl: widget.restaurant.imageUrl,
//                           name: widget.restaurant.name,
//                           cuisineType: widget.restaurant.cuisineType,
//                           rating: widget.restaurant.rating,
//                           reviewCount: widget.restaurant.reviewCount,
//                           deliveryTimeLabel: widget.restaurant.deliveryTimeLabel,
//                           deliveryFeeLabel: widget.restaurant.deliveryFeeLabel,
//                           distanceLabel: widget.restaurant.distanceLabel,
//                           isOpen: widget.restaurant.isOpen,
//                           isFavorite: widget.restaurant.isFavorite,
//                           onFavoriteTap: () {},
//                           onBack: () => Navigator.pop(context),
//                         ),
//                       ),

//                       // ── Category tabs ────────────────────────
//                       if (!vm.isLoading && vm.categories.isNotEmpty) ...[
//                         const SliverToBoxAdapter(child: SizedBox(height: 16)),
//                         SliverToBoxAdapter(
//                           child: MenuCategoryTabBar(
//                             categoryNames:
//                                 vm.categories.map((c) => c.name).toList(),
//                             categoryIds:
//                                 vm.categories.map((c) => c.id).toList(),
//                             selectedId: vm.selectedCategoryId,
//                             onSelected: vm.selectCategory,
//                           ),
//                         ),
//                       ],

//                       const SliverToBoxAdapter(child: SizedBox(height: 16)),

//                       // ── Menu items ───────────────────────────
//                       SliverPadding(
//                         padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
//                         sliver: vm.isLoading
//                             ? const SliverToBoxAdapter(
//                                 child: MenuItemShimmer())
//                             : SliverList(
//                                 delegate: SliverChildBuilderDelegate(
//                                   (_, sectionIndex) {
//                                     final section =
//                                         vm.visibleCategories[sectionIndex];
//                                     return Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Padding(
//                                           padding: const EdgeInsets.only(
//                                               bottom: 12, top: 8),
//                                           child: Text(
//                                             section.name,
//                                             style: AppTextStyles.h3,
//                                           ),
//                                         ),
//                                         ...section.items.map((item) =>
//                                             MenuItemCard(
//                                               item: item,
//                                               quantity:
//                                                   cart.quantityOf(item.id),
//                                               onAdd: () => cart.addItem(
//                                                 item,
//                                                 widget.restaurant.id,
//                                                 widget.restaurant.name,
//                                               ),
//                                               onRemove: () =>
//                                                   cart.removeItem(item.id),
//                                             )),
//                                         const SizedBox(height: 8),
//                                       ],
//                                     );
//                                   },
//                                   childCount: vm.visibleCategories.length,
//                                 ),
//                               ),
//                       ),
//                     ],
//                   ),
//             // ── Cart bar ──────────────────────────────────
//             bottomNavigationBar: cart.isEmpty
//                 ? null
//                 : CartBottomBar(
//                     itemCount: cart.totalCount,
//                     totalLabel: cart.totalLabel,
//                     onViewCart: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => const CartScreen(),
//                         ),
//                       );
//                     },
//                   ),
//           );
//         },
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────
// // ErrorView
// // ─────────────────────────────────────────────
// class _ErrorView extends StatelessWidget {
//   final VoidCallback onRetry;
//   const _ErrorView({required this.onRetry});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Text('😕', style: TextStyle(fontSize: 48)),
//           const SizedBox(height: 16),
//           Text('Failed to load menu', style: AppTextStyles.h3),
//           const SizedBox(height: 8),
//           Text(
//             'Check your connection and try again',
//             style:
//                 AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton(
//             onPressed: onRetry,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primary,
//               foregroundColor: Colors.white,
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
//               shape: const RoundedRectangleBorder(
//                   borderRadius: AppRadius.full),
//             ),
//             child: Text('Retry', style: AppTextStyles.button),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // forward ref to avoid circular import — CartScreen is defined in cart/
// // ignore: unused_element
// class CartScreen extends StatelessWidget {
//   const CartScreen({super.key});
//   @override
//   Widget build(BuildContext context) {
//     // will be replaced by the real CartScreen import
//     return const SizedBox.shrink();
//   }
// }


import 'package:flutter/material.dart';
import 'package:food_delivery/features/home/cart/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:food_delivery/features/home/cart/viewmodel/cart_viewmodel.dart';
import 'viewmodel/restaurant_viewmodel.dart';
import 'widgets/restaurant_widgets.dart';

class RestaurantScreen extends StatefulWidget {
  final RestaurantModel restaurant;

  const RestaurantScreen({super.key, required this.restaurant});

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  late final RestaurantViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = RestaurantViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _vm.loadMenu(widget.restaurant.id);
    });
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Consumer2<RestaurantViewModel, CartViewModel>(
        builder: (context, vm, cart, _) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: vm.hasError
                ? _ErrorView(
                    onRetry: () => vm.loadMenu(widget.restaurant.id),
                  )
                : CustomScrollView(
                    slivers: [
                      // ── Hero header ─────────────────────────
                      SliverToBoxAdapter(
                        child: RestaurantHeroHeader(
                          imageUrl: widget.restaurant.imageUrl,
                          name: widget.restaurant.name,
                          cuisineType: widget.restaurant.cuisineType,
                          rating: widget.restaurant.rating,
                          reviewCount: widget.restaurant.reviewCount,
                          deliveryTimeLabel: widget.restaurant.deliveryTimeLabel,
                          deliveryFeeLabel: widget.restaurant.deliveryFeeLabel,
                          distanceLabel: widget.restaurant.distanceLabel,
                          isOpen: widget.restaurant.isOpen,
                          isFavorite: widget.restaurant.isFavorite,
                          onFavoriteTap: () {},
                          onBack: () => Navigator.pop(context),
                        ),
                      ),

                      // ── Category tabs ────────────────────────
                      if (!vm.isLoading && vm.categories.isNotEmpty) ...[
                        const SliverToBoxAdapter(child: SizedBox(height: 16)),
                        SliverToBoxAdapter(
                          child: MenuCategoryTabBar(
                            categoryNames:
                                vm.categories.map((c) => c.name).toList(),
                            categoryIds:
                                vm.categories.map((c) => c.id).toList(),
                            selectedId: vm.selectedCategoryId,
                            onSelected: vm.selectCategory,
                          ),
                        ),
                      ],

                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      // ── Menu items ───────────────────────────
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                        sliver: vm.isLoading
                            ? const SliverToBoxAdapter(
                                child: MenuItemShimmer())
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (_, sectionIndex) {
                                    final section =
                                        vm.visibleCategories[sectionIndex];
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12, top: 8),
                                          child: Text(
                                            section.name,
                                            style: AppTextStyles.h3,
                                          ),
                                        ),
                                        ...section.items.map((item) =>
                                            MenuItemCard(
                                              item: item,
                                              quantity:
                                                  cart.quantityOf(item.id),
                                              onAdd: () => cart.addItem(
                                                item,
                                                widget.restaurant.id,
                                                widget.restaurant.name,
                                              ),
                                              onRemove: () =>
                                                  cart.removeItem(item.id),
                                            )),
                                        const SizedBox(height: 8),
                                      ],
                                    );
                                  },
                                  childCount: vm.visibleCategories.length,
                                ),
                              ),
                      ),
                    ],
                  ),
            // ── Cart bar ──────────────────────────────────
            bottomNavigationBar: cart.isEmpty
                ? null
                : CartBottomBar(
                    itemCount: cart.totalCount,
                    totalLabel: cart.totalLabel,
                    onViewCart: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CartScreen(),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ErrorView
// ─────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😕', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Failed to load menu', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'Check your connection and try again',
            style:
                AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.full),
            ),
            child: Text('Retry', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}