import 'package:cloud_firestore/cloud_firestore.dart';
import '../fixtures/mock_home_data.dart';
import '../models/home_models.dart';

class FirestoreHomeService {
  FirestoreHomeService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get categoriesRef =>
      _firestore.collection('categories');

  CollectionReference<Map<String, dynamic>> get bannersRef =>
      _firestore.collection('banners');

  CollectionReference<Map<String, dynamic>> get restaurantsRef =>
      _firestore.collection('restaurants');

  CollectionReference<Map<String, dynamic>> get userFavoritesRef =>
      _firestore.collection('user_favorites');

  // Future<void> uploadInitialMockData() async {
  //   final batch = _firestore.batch();

  //   for (final category in mockCategories) {
  //     final ref = categoriesRef.doc(category.id);
  //     batch.set(ref, category.toJson());
  //   }

  //   for (final banner in mockBanners) {
  //     final ref = bannersRef.doc(banner.id);
  //     batch.set(ref, banner.toJson());
  //   }

  //   for (final restaurant in mockRestaurants) {
  //     final ref = restaurantsRef.doc(restaurant.id);
  //     batch.set(ref, restaurant.toJson());
  //   }

  //   await batch.commit();
  // }

  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await categoriesRef.get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<BannerModel>> getBanners() async {
    final snapshot = await bannersRef.get();
    return snapshot.docs
        .map((doc) => BannerModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<RestaurantModel>> getAllRestaurants() async {
    final snapshot = await restaurantsRef.get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<String>> getFavoriteRestaurantIds(String userId) async {
    final snapshot = await userFavoritesRef.doc(userId).get();
    if (!snapshot.exists) return [];
    final data = snapshot.data();
    return List<String>.from(data?['restaurant_ids'] as List<dynamic>? ?? []);
  }

  Future<void> setRestaurantFavorite(
      String userId, String restaurantId, bool isFavorite) async {
    final docRef = userFavoritesRef.doc(userId);
    if (isFavorite) {
      await docRef.set(
        {'restaurant_ids': FieldValue.arrayUnion([restaurantId])},
        SetOptions(merge: true),
      );
    } else {
      await docRef.set(
        {'restaurant_ids': FieldValue.arrayRemove([restaurantId])},
        SetOptions(merge: true),
      );
    }
  }

  Future<List<RestaurantModel>> getFeaturedRestaurants() async {
    final snapshot = await restaurantsRef
        .where('is_featured', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<RestaurantModel>> getNearbyRestaurants() async {
    final snapshot = await restaurantsRef.orderBy('distance_km').get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<RestaurantModel>> getRestaurantsByCategory(String categoryId) async {
    if (categoryId == 'all') return getNearbyRestaurants();

    final snapshot = await restaurantsRef
        .where('category_id', isEqualTo: categoryId)
        .orderBy('distance_km')
        .get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<RestaurantModel>> searchRestaurants(String query) async {
    if (query.isEmpty) return getNearbyRestaurants();

    final lowerQuery = query.toLowerCase();
    final allRestaurants = await getAllRestaurants();
    return allRestaurants.where((restaurant) {
      return restaurant.name.toLowerCase().contains(lowerQuery) ||
          restaurant.cuisineType.toLowerCase().contains(lowerQuery) ||
          restaurant.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  Future<void> addRestaurant(RestaurantModel restaurant) async {
    await restaurantsRef.doc(restaurant.id).set(restaurant.toJson());
  }

  Future<void> updateRestaurant(RestaurantModel restaurant) async {
    await restaurantsRef.doc(restaurant.id).update(restaurant.toJson());
  }

  Future<void> deleteRestaurant(String restaurantId) async {
    await restaurantsRef.doc(restaurantId).delete();
  }
}
