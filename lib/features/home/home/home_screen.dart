import 'package:flutter/material.dart';
import 'package:food_delivery/core/services/location_service.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/features/home/home/home_widgets.dart';
import 'package:food_delivery/features/home/restaurant/restaurant_screen.dart' as rs;
import 'package:food_delivery/features/home/profile/viewmodel/profile_viewmodel.dart';
import 'package:food_delivery/features/home/viewmodel/home_viewmodel.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/shared_widgets.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    // init بعد أول frame عشان الـ context يبقا جاهز
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().init();
      context.read<ProfileViewModel>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer2<HomeViewModel, ProfileViewModel>(
          builder: (context, vm, profileVm, _) {
            if (vm.hasError) return _ErrorView(onRetry: vm.refresh);

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: vm.refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // ── App Bar ──────────────────────────────────
                  SliverToBoxAdapter(
                    child: _HomeAppBar(
                      profile: profileVm.profile,
                      isFetchingLocation: _isFetchingLocation,
                      onLocationTap: () => _updateCurrentLocation(context),
                    ),
                  ),

                  // ── Search ───────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: HomeSearchBar(
                        onChanged: vm.onSearchChanged,
                        onFilterTap: () {},
                      ),
                    ),
                  ),

                  // ── Promo Banners ─────────────────────────────
                  if (!vm.isSearching) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: vm.isLoading
                            ? const AppShimmer(
                                width: double.infinity,
                                height: 180,
                                borderRadius: AppRadius.lg,
                              )
                            : PromoBannerSlider(
                                banners: vm.banners,
                                currentIndex: vm.currentBannerIndex,
                                onPageChanged: vm.onBannerChanged,
                              ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),

                    // ── Categories ────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: vm.isLoading
                            ? const SizedBox(
                                height: 44,
                                child: AppShimmer(
                                  width: double.infinity,
                                  height: 44,
                                  borderRadius: AppRadius.full,
                                ),
                              )
                            : CategoryTabBar(
                                categories: vm.categories,
                                selectedId: vm.selectedCategoryId,
                                onSelected: vm.onCategorySelected,
                              ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 28)),

                    // ── Featured ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SectionHeader(
                          title: '🔥 Featured',
                          actionLabel: 'See all',
                          onAction: () {},
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 14)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: vm.isLoading
                            ? const FeaturedRestaurantShimmer()
                            : SizedBox(
                                height: 260,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: vm.featuredRestaurants.length,
                                  itemBuilder: (_, i) {
                                    final r = vm.featuredRestaurants[i];
                                    return FeaturedRestaurantCard(
                                      restaurant: r,
                                      onTap: () =>
                                          _navigateToRestaurant(context, r.id),
                                      onFavoriteTap: () =>
                                          vm.toggleFavorite(r.id),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 28)),
                  ],

                  // ── Nearby / Search Results ────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: vm.isSearching
                            ? '🔍 Results for "${vm.searchQuery}"'
                            : '📍 Nearby Restaurants',
                        actionLabel: vm.isSearching ? null : 'See all',
                        onAction: vm.isSearching ? null : () {},
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 14)),

                  if (vm.isLoading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: NearbyRestaurantShimmer(),
                      ),
                    )
                  else if (vm.filteredRestaurants.isEmpty)
                    const SliverToBoxAdapter(child: _EmptyState())
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final r = vm.filteredRestaurants[i];
                            return NearbyRestaurantCard(
                              restaurant: r,
                              onTap: () => _navigateToRestaurant(context, r.id),
                              onFavoriteTap: () => vm.toggleFavorite(r.id),
                            );
                          },
                          childCount: vm.filteredRestaurants.length,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _updateCurrentLocation(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final profileVm = context.read<ProfileViewModel>();
    if (profileVm.profile == null) {
      await profileVm.init();
    }
    if (!mounted) return;

    if (profileVm.profile == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to save location: profile data not loaded.')),
      );
      return;
    }

    setState(() => _isFetchingLocation = true);
    try {
      final locationService = LocationService();
      final position = await locationService.getCurrentPosition();

      if (position == null) {
        final serviceEnabled = await locationService.isLocationServiceEnabled();
        final deniedForever = await locationService.isPermissionPermanentlyDenied();

        if (mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(!serviceEnabled
                  ? 'Please enable location services on your device.'
                  : deniedForever
                      ? 'Location permission is denied permanently. Allow it from app settings.'
                      : 'Location permission denied or unavailable.'),
            ),
          );
        }
        return;
      }

      final addressText = await locationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final existingAddress = profileVm.profile!.addresses.isNotEmpty
          ? profileVm.profile!.addresses.firstWhere(
              (addr) => addr.label.toLowerCase() == 'home',
              orElse: () => profileVm.profile!.addresses.first,
            )
          : null;

      final updatedAddress = DeliveryAddress(
        id: existingAddress?.id ?? 'home',
        label: 'Home',
        address: addressText,
        lat: position.latitude,
        lng: position.longitude,
      );

      await profileVm.updateDefaultAddress(updatedAddress);

      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Current location saved to your profile.')),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to get current location. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  void _navigateToRestaurant(BuildContext context, String restaurantId) {
    final vm = context.read<HomeViewModel>();
    // find the restaurant from any list
    final all = [
      ...vm.featuredRestaurants,
      ...vm.nearbyRestaurants,
    ];
    final restaurant = all.firstWhere(
      (r) => r.id == restaurantId,
      orElse: () => all.first,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => rs.RestaurantScreen(restaurant: restaurant),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HomeAppBar
// ─────────────────────────────────────────────
class _HomeAppBar extends StatelessWidget {
  final UserProfile? profile;
  final bool isFetchingLocation;
  final VoidCallback onLocationTap;

  const _HomeAppBar({
    this.profile,
    required this.isFetchingLocation,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final addressText = profile != null && profile!.addresses.isNotEmpty
      ? '${profile!.addresses.first.label} • ${LocationService().formatAddressForAppBar(profile!.addresses.first.address)}'
      : 'Home • 123 Main Street';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          // Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Delivering to',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 16, color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(addressText, style: AppTextStyles.h4),
              ],
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: isFetchingLocation ? null : onLocationTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.md,
                        ),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                      ),
                      child: isFetchingLocation
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location,
                              color: AppColors.textPrimary, size: 22),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Stack(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.md,
                          boxShadow: AppShadows.card,
                        ),
                        child: const Icon(Icons.notifications_outlined,
                            color: AppColors.textPrimary, size: 22),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('No restaurants found', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'Try a different search or category',
            style:
                AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Error View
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
          Text('Something went wrong', style: AppTextStyles.h3),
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
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.full),
            ),
            child: Text('Retry', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}
