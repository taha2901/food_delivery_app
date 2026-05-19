import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/home_models.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';

class SearchViewModel extends ChangeNotifier {
  bool _initialized = false;
  bool isLoading = false;
  bool hasError = false;
  bool isIdle = true;
  String searchQuery = '';
  String get query => searchQuery;
  String selectedCategoryId = 'all';

  final List<RestaurantModel> _allRestaurants = [
    RestaurantModel(
      id: 's1',
      name: 'Moonlight Sushi',
      imageUrl: 'https://images.pexels.com/photos/357756/pexels-photo-357756.jpeg',
      cuisineType: 'Japanese',
      rating: 4.8,
      reviewCount: 88,
      deliveryTimeMin: 20,
      deliveryTimeMax: 30,
      deliveryFee: 2.99,
      minimumOrder: 10.0,
      isOpen: true,
      isFeatured: false,
      isFavorite: false,
      categoryId: 'sushi',
      distanceKm: 1.4,
      tags: ['sushi', 'seafood'],
    ),
    RestaurantModel(
      id: 's2',
      name: 'Burger Base',
      imageUrl: 'https://images.pexels.com/photos/1639565/pexels-photo-1639565.jpeg',
      cuisineType: 'American',
      rating: 4.6,
      reviewCount: 72,
      deliveryTimeMin: 15,
      deliveryTimeMax: 25,
      deliveryFee: 0.0,
      minimumOrder: 10.0,
      isOpen: true,
      isFeatured: false,
      isFavorite: false,
      categoryId: 'burger',
      distanceKm: 0.9,
      tags: ['burger', 'fast food'],
    ),
  ];

  List<RestaurantModel> results = [];
  List<CategoryModel> categories = const [
    CategoryModel(id: 'all', name: 'All', emoji: '🍽️'),
    CategoryModel(id: 'pizza', name: 'Pizza', emoji: '🍕'),
    CategoryModel(id: 'sushi', name: 'Sushi', emoji: '🍣'),
    CategoryModel(id: 'burger', name: 'Burger', emoji: '🍔'),
  ];

  bool get isEmpty => results.isEmpty;

  void init() {
    if (_initialized) return;
    _initialized = true;
    results = [];
    isIdle = true;
    notifyListeners();
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    if (value.isEmpty) {
      isIdle = true;
      results = [];
      notifyListeners();
      return;
    }

    isIdle = false;
    _filter();
  }

  void clearSearch() {
    searchQuery = '';
    selectedCategoryId = 'all';
    isIdle = true;
    results = [];
    notifyListeners();
  }

  void onCategorySelected(String id) {
    selectedCategoryId = id;
    if (searchQuery.isNotEmpty) {
      _filter();
    }
  }

  void _filter() {
    final query = searchQuery.toLowerCase();
    results = _allRestaurants.where((restaurant) {
      final matchesQuery = restaurant.name.toLowerCase().contains(query) ||
          restaurant.cuisineType.toLowerCase().contains(query) ||
          restaurant.tags.any((tag) => tag.toLowerCase().contains(query));
      final matchesCategory = selectedCategoryId == 'all' ||
          restaurant.categoryId == selectedCategoryId;
      return matchesQuery && matchesCategory;
    }).toList();
    hasError = false;
    notifyListeners();
  }
}
