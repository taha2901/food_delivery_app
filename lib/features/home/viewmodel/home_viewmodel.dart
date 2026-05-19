import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:food_delivery/data/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _repository;
  late final StreamSubscription<User?> _authSubscription;

  bool isLoading = true;
  bool hasError = false;
  bool isSearching = false;
  String searchQuery = '';
  int currentBannerIndex = 0;
  String selectedCategoryId = 'all';
  String? uploadErrorMessage;
  String? uploadResultMessage;

  List<BannerModel> banners = [];
  List<CategoryModel> categories = [];
  List<RestaurantModel> featuredRestaurants = [];
  List<RestaurantModel> nearbyRestaurants = [];
  List<String> favoriteRestaurantIds = [];

  List<RestaurantModel> get favoriteRestaurants {
    final all = [...featuredRestaurants, ...nearbyRestaurants];
    final mapping = <String, RestaurantModel>{};
    for (final restaurant in all) {
      if (favoriteRestaurantIds.contains(restaurant.id)) {
        mapping[restaurant.id] = restaurant;
      }
    }
    return mapping.values.toList();
  }

  HomeViewModel({HomeRepository? repository})
      : _repository = repository ?? HomeRepositoryImpl() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        favoriteRestaurantIds = [];
        featuredRestaurants = _applyFavorites(featuredRestaurants);
        nearbyRestaurants = _applyFavorites(nearbyRestaurants);
        notifyListeners();
      } else {
        if (!isLoading) {
          refresh();
        }
      }
    });
  }

  List<RestaurantModel> get filteredRestaurants {
    var results = nearbyRestaurants;

    if (selectedCategoryId != 'all') {
      results = results.where((restaurant) {
        return restaurant.categoryId == selectedCategoryId ||
            restaurant.tags.contains(selectedCategoryId);
      }).toList();
    }

    if (searchQuery.isEmpty) return results;

    final query = searchQuery.toLowerCase();
    return results.where((restaurant) {
      return restaurant.name.toLowerCase().contains(query) ||
          restaurant.cuisineType.toLowerCase().contains(query) ||
          restaurant.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  void init() {
    if (!isLoading) return;
    refresh();
  }

  Future<bool> refresh() async {
    isLoading = true;
    hasError = false;
    uploadErrorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 250));

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;

      banners = await _repository.getBanners();
      categories = await _repository.getCategories();
      featuredRestaurants = await _repository.getFeaturedRestaurants();
      nearbyRestaurants = await _repository.getNearbyRestaurants();
      if (userId != null) {
        favoriteRestaurantIds =
            await _repository.getFavoriteRestaurantIds(userId);
      } else {
        favoriteRestaurantIds = [];
      }
      featuredRestaurants = _applyFavorites(featuredRestaurants);
      nearbyRestaurants = _applyFavorites(nearbyRestaurants);
      isLoading = false;
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('HomeViewModel.refresh failed: $error');
      isLoading = false;
      hasError = true;
      uploadErrorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadStaticData() async {
    isLoading = true;
    hasError = false;
    uploadErrorMessage = null;
    notifyListeners();

    try {
      // await _repository.uploadMockDataToFirestore();
      final refreshSuccess = await refresh();
      if (refreshSuccess) {
        uploadResultMessage = 'Static data uploaded to Firestore.';
      } else {
        uploadResultMessage =
            'Upload succeeded, but Firestore read failed. Please check Firebase rules.';
      }
      isLoading = false;
      notifyListeners();
      return refreshSuccess;
    } catch (error, stackTrace) {
      debugPrint('HomeViewModel.uploadStaticData failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      isLoading = false;
      hasError = true;
      uploadErrorMessage = error.toString();
      uploadResultMessage =
          'Upload failed: ${error.toString()}. Please check Firebase rules.';
      notifyListeners();
      return false;
    }
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    isSearching = value.isNotEmpty;
    notifyListeners();
  }

  void onBannerChanged(int index) {
    currentBannerIndex = index;
    notifyListeners();
  }

  void onCategorySelected(String id) {
    selectedCategoryId = id;
    notifyListeners();
  }

  Future<void> toggleFavorite(String restaurantId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    final isFavorite = favoriteRestaurantIds.contains(restaurantId);
    final updatedFavoriteState = !isFavorite;

    if (updatedFavoriteState) {
      favoriteRestaurantIds = [...favoriteRestaurantIds, restaurantId];
    } else {
      favoriteRestaurantIds = favoriteRestaurantIds
          .where((id) => id != restaurantId)
          .toList();
    }

    featuredRestaurants = _applyFavorites(featuredRestaurants);
    nearbyRestaurants = _applyFavorites(nearbyRestaurants);
    notifyListeners();

    if (userId != null) {
      try {
        await _repository.setRestaurantFavorite(
          userId,
          restaurantId,
          updatedFavoriteState,
        );
      } catch (_) {
        // rollback on failure
        if (updatedFavoriteState) {
          favoriteRestaurantIds = favoriteRestaurantIds
              .where((id) => id != restaurantId)
              .toList();
        } else {
          favoriteRestaurantIds = [...favoriteRestaurantIds, restaurantId];
        }
        featuredRestaurants = _applyFavorites(featuredRestaurants);
        nearbyRestaurants = _applyFavorites(nearbyRestaurants);
        notifyListeners();
      }
    }
  }

  List<RestaurantModel> _applyFavorites(List<RestaurantModel> restaurants) {
    return restaurants
        .map((restaurant) => restaurant.copyWith(
              isFavorite: favoriteRestaurantIds.contains(restaurant.id),
            ))
        .toList();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
