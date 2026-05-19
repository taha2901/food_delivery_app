// ============================================================
// models/category_model.dart
// ============================================================
class CategoryModel {
  final String id;
  final String name;
  final String emoji;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
      };
}

// ============================================================
// models/restaurant_model.dart
// ============================================================
class RestaurantModel {
  final String id;
  final String name;
  final String imageUrl;
  final String cuisineType;
  final double rating;
  final int reviewCount;
  final int deliveryTimeMin;
  final int deliveryTimeMax;
  final double deliveryFee;
  final double minimumOrder;
  final bool isOpen;
  final bool isFeatured;
  final bool isFavorite;
  final String categoryId;
  final double distanceKm;
  final List<String> tags;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.cuisineType,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTimeMin,
    required this.deliveryTimeMax,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.isOpen,
    required this.isFeatured,
    required this.isFavorite,
    required this.categoryId,
    required this.distanceKm,
    required this.tags,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) =>
      RestaurantModel(
        id: json['id'] as String,
        name: json['name'] as String,
        imageUrl: json['image_url'] as String,
        cuisineType: json['cuisine_type'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviewCount: json['review_count'] as int,
        deliveryTimeMin: json['delivery_time_min'] as int,
        deliveryTimeMax: json['delivery_time_max'] as int,
        deliveryFee: (json['delivery_fee'] as num).toDouble(),
        minimumOrder: (json['minimum_order'] as num).toDouble(),
        isOpen: json['is_open'] as bool,
        isFeatured: json['is_featured'] as bool,
        isFavorite: json['is_favorite'] as bool? ?? false,
        categoryId: json['category_id'] as String,
        distanceKm: (json['distance_km'] as num).toDouble(),
        tags: List<String>.from(json['tags'] as List),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image_url': imageUrl,
        'cuisine_type': cuisineType,
        'rating': rating,
        'review_count': reviewCount,
        'delivery_time_min': deliveryTimeMin,
        'delivery_time_max': deliveryTimeMax,
        'delivery_fee': deliveryFee,
        'minimum_order': minimumOrder,
        'is_open': isOpen,
        'is_featured': isFeatured,
        'is_favorite': isFavorite,
        'category_id': categoryId,
        'distance_km': distanceKm,
        'tags': tags,
      };

  RestaurantModel copyWith({bool? isFavorite}) => RestaurantModel(
        id: id,
        name: name,
        imageUrl: imageUrl,
        cuisineType: cuisineType,
        rating: rating,
        reviewCount: reviewCount,
        deliveryTimeMin: deliveryTimeMin,
        deliveryTimeMax: deliveryTimeMax,
        deliveryFee: deliveryFee,
        minimumOrder: minimumOrder,
        isOpen: isOpen,
        isFeatured: isFeatured,
        isFavorite: isFavorite ?? this.isFavorite,
        categoryId: categoryId,
        distanceKm: distanceKm,
        tags: tags,
      );

  String get deliveryTimeLabel => '$deliveryTimeMin–$deliveryTimeMax min';
  String get deliveryFeeLabel =>
      deliveryFee == 0 ? 'Free delivery' : '\$${deliveryFee.toStringAsFixed(2)}';
  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';
}

// ============================================================
// models/banner_model.dart
// ============================================================
class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String backgroundColor;
  final String? actionRoute;

  const BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.backgroundColor,
    this.actionRoute,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) => BannerModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        imageUrl: json['image_url'] as String,
        backgroundColor: json['background_color'] as String,
        actionRoute: json['action_route'] as String?,
      );
}
