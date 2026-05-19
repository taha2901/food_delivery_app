import '../models/home_models.dart';

/// ─────────────────────────────────────────────────────────
/// MockHomeDataSource
///
/// بيحاكي الـ API responses بـ realistic data.
/// لما تضيف Cubit بعدين، غير الـ repository يبعت
/// لـ RemoteDataSource بدل MockHomeDataSource.
/// الـ models مش هتتغير خالص.
/// ─────────────────────────────────────────────────────────
class MockHomeDataSource {
  // Simulate network delay
  static const _delay = Duration(milliseconds: 800);

  Future<List<CategoryModel>> fetchCategories() async {
    await Future.delayed(_delay);
    return _categories;
  }

  Future<List<BannerModel>> fetchBanners() async {
    await Future.delayed(_delay);
    return _banners;
  }

  Future<List<RestaurantModel>> fetchFeaturedRestaurants() async {
    await Future.delayed(_delay);
    return _restaurants.where((r) => r.isFeatured).toList();
  }

  Future<List<RestaurantModel>> fetchNearbyRestaurants() async {
    await Future.delayed(_delay);
    final sorted = List<RestaurantModel>.from(_restaurants)
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return sorted;
  }

  Future<List<RestaurantModel>> fetchRestaurantsByCategory(
      String categoryId) async {
    await Future.delayed(_delay);
    if (categoryId == 'all') return _restaurants;
    return _restaurants.where((r) => r.categoryId == categoryId).toList();
  }

  Future<List<RestaurantModel>> searchRestaurants(String query) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final q = query.toLowerCase();
    return _restaurants
        .where((r) =>
            r.name.toLowerCase().contains(q) ||
            r.cuisineType.toLowerCase().contains(q) ||
            r.tags.any((t) => t.toLowerCase().contains(q)))
        .toList();
  }
}

// ────────────────────────── Static Mock Data ──────────────────────────

const _categories = [
  CategoryModel(id: 'all', name: 'All', emoji: '🍽️'),
  CategoryModel(id: 'burgers', name: 'Burgers', emoji: '🍔'),
  CategoryModel(id: 'pizza', name: 'Pizza', emoji: '🍕'),
  CategoryModel(id: 'sushi', name: 'Sushi', emoji: '🍣'),
  CategoryModel(id: 'chicken', name: 'Chicken', emoji: '🍗'),
  CategoryModel(id: 'healthy', name: 'Healthy', emoji: '🥗'),
  CategoryModel(id: 'dessert', name: 'Desserts', emoji: '🍰'),
  CategoryModel(id: 'drinks', name: 'Drinks', emoji: '🧃'),
];

const _banners = [
  BannerModel(
    id: 'b1',
    title: '50% OFF your first order',
    subtitle: 'Use code WELCOME50',
    imageUrl: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=600',
    backgroundColor: '#FF5722',
    actionRoute: '/promo/welcome',
  ),
  BannerModel(
    id: 'b2',
    title: 'Free delivery weekends',
    subtitle: 'On orders above \$15',
    imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=600',
    backgroundColor: '#1976D2',
    actionRoute: '/promo/weekend',
  ),
  BannerModel(
    id: 'b3',
    title: 'New: Sushi Festival 🍣',
    subtitle: 'Try 20+ new restaurants',
    imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=600',
    backgroundColor: '#00897B',
    actionRoute: '/category/sushi',
  ),
];

final _restaurants = [
  const RestaurantModel(
    id: 'r1',
    name: 'Burger Craft',
    imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
    cuisineType: 'American • Burgers',
    rating: 4.8,
    reviewCount: 2341,
    deliveryTimeMin: 20,
    deliveryTimeMax: 30,
    deliveryFee: 0,
    minimumOrder: 10,
    isOpen: true,
    isFeatured: true,
    isFavorite: false,
    categoryId: 'burgers',
    distanceKm: 0.8,
    tags: ['burger', 'fries', 'american', 'fast food'],
  ),
  const RestaurantModel(
    id: 'r2',
    name: 'Pizza Roma',
    imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600',
    cuisineType: 'Italian • Pizza',
    rating: 4.6,
    reviewCount: 1876,
    deliveryTimeMin: 25,
    deliveryTimeMax: 40,
    deliveryFee: 1.99,
    minimumOrder: 15,
    isOpen: true,
    isFeatured: true,
    isFavorite: true,
    categoryId: 'pizza',
    distanceKm: 1.2,
    tags: ['pizza', 'pasta', 'italian'],
  ),
  const RestaurantModel(
    id: 'r3',
    name: 'Tokyo Garden',
    imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=600',
    cuisineType: 'Japanese • Sushi',
    rating: 4.9,
    reviewCount: 3102,
    deliveryTimeMin: 35,
    deliveryTimeMax: 50,
    deliveryFee: 2.99,
    minimumOrder: 25,
    isOpen: true,
    isFeatured: true,
    isFavorite: false,
    categoryId: 'sushi',
    distanceKm: 2.1,
    tags: ['sushi', 'ramen', 'japanese', 'healthy'],
  ),
  const RestaurantModel(
    id: 'r4',
    name: 'Crispy Wings',
    imageUrl: 'https://images.unsplash.com/photo-1569058242253-92a9c755a0ec?w=600',
    cuisineType: 'American • Chicken',
    rating: 4.5,
    reviewCount: 987,
    deliveryTimeMin: 15,
    deliveryTimeMax: 25,
    deliveryFee: 0,
    minimumOrder: 8,
    isOpen: true,
    isFeatured: false,
    isFavorite: false,
    categoryId: 'chicken',
    distanceKm: 0.5,
    tags: ['chicken', 'wings', 'fast food'],
  ),
  const RestaurantModel(
    id: 'r5',
    name: 'Green Bowl',
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=600',
    cuisineType: 'Healthy • Salads',
    rating: 4.7,
    reviewCount: 654,
    deliveryTimeMin: 20,
    deliveryTimeMax: 35,
    deliveryFee: 1.49,
    minimumOrder: 12,
    isOpen: true,
    isFeatured: true,
    isFavorite: true,
    categoryId: 'healthy',
    distanceKm: 1.7,
    tags: ['healthy', 'salad', 'vegan', 'bowls'],
  ),
  const RestaurantModel(
    id: 'r6',
    name: 'Sweet Corner',
    imageUrl: 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=600',
    cuisineType: 'Desserts • Bakery',
    rating: 4.4,
    reviewCount: 432,
    deliveryTimeMin: 20,
    deliveryTimeMax: 30,
    deliveryFee: 0.99,
    minimumOrder: 10,
    isOpen: false,
    isFeatured: false,
    isFavorite: false,
    categoryId: 'dessert',
    distanceKm: 2.8,
    tags: ['dessert', 'cake', 'bakery', 'sweets'],
  ),
];
