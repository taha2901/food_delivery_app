import 'package:flutter/material.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/features/home/viewmodel/home_viewmodel.dart';
import 'package:food_delivery/features/home/home/home_widgets.dart';
import 'package:food_delivery/features/home/restaurant/restaurant_screen.dart' as rs;
import 'package:food_delivery/shared/widgets/shared_widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeVm = context.watch<HomeViewModel>();
    final favorites = homeVm.favoriteRestaurants;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Favorites', style: AppTextStyles.h3),
        centerTitle: false,
      ),
      body: favorites.isEmpty
          ? const _EmptyFavorites()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemBuilder: (context, index) {
                final restaurant = favorites[index];
                return NearbyRestaurantCard(
                  restaurant: restaurant,
                  onTap: () => _navigateToRestaurant(context, restaurant),
                  onFavoriteTap: () => homeVm.toggleFavorite(restaurant.id),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: favorites.length,
            ),
    );
  }

  void _navigateToRestaurant(BuildContext context, RestaurantModel restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => rs.RestaurantScreen(restaurant: restaurant),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💖', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 18),
            Text('No favorites yet', style: AppTextStyles.h3),
            const SizedBox(height: 10),
            Text(
              'Tap the heart icon on restaurants to save them here.',
              style:
                  AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
