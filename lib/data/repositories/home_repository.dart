import '../models/home_models.dart';
import '../services/firestore_home_service.dart';

/// ─────────────────────────────────────────────────────────
/// HomeRepository
///
/// الـ ViewModel بيتكلم مع الـ Repository فقط.
/// الـ Repository هو اللي يقرر يجيب من Mock أو Real API.
/// لما تضيف Cubit: الـ Cubit هيستدعي Repository مباشرة
/// والـ Repository هيروح لـ RemoteDataSource.
/// ─────────────────────────────────────────────────────────
abstract class HomeRepository {
  Future<List<CategoryModel>> getCategories();
  Future<List<BannerModel>> getBanners();
  Future<List<RestaurantModel>> getFeaturedRestaurants();
  Future<List<RestaurantModel>> getNearbyRestaurants();
  Future<List<RestaurantModel>> getRestaurantsByCategory(String categoryId);
  Future<List<RestaurantModel>> searchRestaurants(String query);
  Future<List<String>> getFavoriteRestaurantIds(String userId);
  Future<void> setRestaurantFavorite(
      String userId, String restaurantId, bool isFavorite);
  // Future<void> uploadMockDataToFirestore();
}

class HomeRepositoryImpl implements HomeRepository {
  final FirestoreHomeService _firestoreService;

  HomeRepositoryImpl({
    FirestoreHomeService? firestoreService,
  }) : _firestoreService = firestoreService ?? FirestoreHomeService();

  @override
  Future<List<CategoryModel>> getCategories() =>
      _firestoreService.getCategories();

  @override
  Future<List<BannerModel>> getBanners() =>
      _firestoreService.getBanners();

  @override
  Future<List<RestaurantModel>> getFeaturedRestaurants() =>
      _firestoreService.getFeaturedRestaurants();

  @override
  Future<List<RestaurantModel>> getNearbyRestaurants() =>
      _firestoreService.getNearbyRestaurants();

  @override
  Future<List<RestaurantModel>> getRestaurantsByCategory(String categoryId) =>
      _firestoreService.getRestaurantsByCategory(categoryId);

  @override
  Future<List<RestaurantModel>> searchRestaurants(String query) =>
      _firestoreService.searchRestaurants(query);

  @override
  Future<List<String>> getFavoriteRestaurantIds(String userId) =>
      _firestoreService.getFavoriteRestaurantIds(userId);

  @override
  Future<void> setRestaurantFavorite(
          String userId, String restaurantId, bool isFavorite) =>
      _firestoreService.setRestaurantFavorite(
          userId, restaurantId, isFavorite);

  // @override
  // Future<void> uploadMockDataToFirestore() =>
  //     _firestoreService.uploadInitialMockData();
}
