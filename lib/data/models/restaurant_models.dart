// ─────────────────────────────────────────────────────────
// restaurant_models.dart
// MenuItem, MenuCategory, CartItem, Order, Message, UserProfile
// ─────────────────────────────────────────────────────────

// ── MenuItem ──────────────────────────────────────────────
class MenuItem {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final bool isAvailable;
  final bool isPopular;
  final bool isVeg;
  final List<String> allergens;
  final double? discountedPrice;

  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.isAvailable,
    this.isPopular = false,
    this.isVeg = false,
    this.allergens = const [],
    this.discountedPrice,
  });

  double get effectivePrice => discountedPrice ?? price;
  bool get hasDiscount => discountedPrice != null && discountedPrice! < price;
  String get priceLabel => '\$${effectivePrice.toStringAsFixed(2)}';

  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
        id: j['id'],
        categoryId: j['category_id'],
        name: j['name'],
        description: j['description'],
        imageUrl: j['image_url'],
        price: (j['price'] as num).toDouble(),
        isAvailable: j['is_available'] ?? true,
        isPopular: j['is_popular'] ?? false,
        isVeg: j['is_veg'] ?? false,
        allergens: List<String>.from(j['allergens'] ?? []),
        discountedPrice: j['discounted_price'] != null
            ? (j['discounted_price'] as num).toDouble()
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'name': name,
        'description': description,
        'image_url': imageUrl,
        'price': price,
        'is_available': isAvailable,
        'is_popular': isPopular,
        'is_veg': isVeg,
        'allergens': allergens,
        'discounted_price': discountedPrice,
      };
}

// ── MenuCategory ──────────────────────────────────────────
class MenuCategory {
  final String id;
  final String name;
  final List<MenuItem> items;

  const MenuCategory({
    required this.id,
    required this.name,
    required this.items,
  });
}

// ── CartItem ──────────────────────────────────────────────
class CartItem {
  final MenuItem item;
  int quantity;
  final String? note;

  CartItem({required this.item, this.quantity = 1, this.note});

  double get totalPrice => item.effectivePrice * quantity;
  String get totalLabel => '\$${totalPrice.toStringAsFixed(2)}';

  CartItem copyWith({int? quantity, String? note}) =>
      CartItem(item: item, quantity: quantity ?? this.quantity, note: note ?? this.note);

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        item: MenuItem.fromJson(json['item'] as Map<String, dynamic>),
        quantity: json['quantity'] as int,
        note: json['note'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'item': item.toJson(),
        'quantity': quantity,
        'note': note,
      };
}

// ── CartModel ─────────────────────────────────────────────
class CartModel {
  final String userId;
  final String? restaurantId;
  final String? restaurantName;
  final List<CartItem> items;

  const CartModel({
    required this.userId,
    this.restaurantId,
    this.restaurantName,
    this.items = const [],
  });

  bool get isEmpty => items.isEmpty;

  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
        userId: json['user_id'] as String,
        restaurantId: json['restaurant_id'] as String?,
        restaurantName: json['restaurant_name'] as String?,
        items: (json['items'] as List<dynamic>?)
                ?.map((item) => CartItem.fromJson(item as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'restaurant_id': restaurantId,
        'restaurant_name': restaurantName,
        'items': items.map((item) => item.toJson()).toList(),
      };
}

// ── OrderStatus ───────────────────────────────────────────
enum OrderStatus { pending, confirmed, preparing, onTheWay, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => 'Pending',
        OrderStatus.confirmed => 'Confirmed',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.onTheWay => 'On the way',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };
  String get emoji => switch (this) {
        OrderStatus.pending => '🕐',
        OrderStatus.confirmed => '✅',
        OrderStatus.preparing => '👨‍🍳',
        OrderStatus.onTheWay => '🛵',
        OrderStatus.delivered => '🎉',
        OrderStatus.cancelled => '❌',
      };
}

// ── Order ─────────────────────────────────────────────────
class OrderModel {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImageUrl;
  final List<CartItem> items;
  final OrderStatus status;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final DateTime createdAt;
  final String deliveryAddress;
  final String? userId;
  final String? paymentMethodId;
  final String? driverName;
  final String? driverPhone;
  final double? driverLat;
  final double? driverLng;
  final String? trackingChatId;

  const OrderModel({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImageUrl,
    required this.items,
    required this.status,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.createdAt,
    required this.deliveryAddress,
    this.userId,
    this.paymentMethodId,
    this.driverName,
    this.driverPhone,
    this.driverLat,
    this.driverLng,
    this.trackingChatId,
  });

  String get totalLabel => '\$${total.toStringAsFixed(2)}';
  int get itemCount => items.fold(0, (s, i) => s + i.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String,
        restaurantId: json['restaurant_id'] as String,
        restaurantName: json['restaurant_name'] as String,
        restaurantImageUrl: json['restaurant_image_url'] as String,
        items: (json['items'] as List<dynamic>)
            .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
            .toList(),
        status: _statusFromString(json['status'] as String),
        subtotal: (json['subtotal'] as num).toDouble(),
        deliveryFee: (json['delivery_fee'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        createdAt: DateTime.parse(json['created_at'] as String),
        deliveryAddress: json['delivery_address'] as String,
        userId: json['user_id'] as String?,
        paymentMethodId: json['payment_method_id'] as String?,
        driverName: json['driver_name'] as String?,
        driverPhone: json['driver_phone'] as String?,
        driverLat: json['driver_lat'] != null
            ? (json['driver_lat'] as num).toDouble()
            : null,
        driverLng: json['driver_lng'] != null
            ? (json['driver_lng'] as num).toDouble()
            : null,
        trackingChatId: json['tracking_chat_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurant_id': restaurantId,
        'restaurant_name': restaurantName,
        'restaurant_image_url': restaurantImageUrl,
        'items': items.map((item) => item.toJson()).toList(),
        'status': status.name,
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'total': total,
        'created_at': createdAt.toIso8601String(),
        'delivery_address': deliveryAddress,
        'user_id': userId,
        'payment_method_id': paymentMethodId,
        'driver_name': driverName,
        'driver_phone': driverPhone,
        'driver_lat': driverLat,
        'driver_lng': driverLng,
        'tracking_chat_id': trackingChatId,
      };

  static OrderStatus _statusFromString(String status) {
    final normalized = status.trim().toLowerCase();

    return OrderStatus.values.firstWhere(
      (value) {
        final nameMatch = value.name.toLowerCase() == normalized;
        final labelMatch = value.label.toLowerCase() == normalized;
        return nameMatch || labelMatch;
      },
      orElse: () => OrderStatus.pending,
    );
  }

  OrderModel copyWith({
    String? id,
    String? restaurantId,
    String? restaurantName,
    String? restaurantImageUrl,
    List<CartItem>? items,
    OrderStatus? status,
    double? subtotal,
    double? deliveryFee,
    double? total,
    DateTime? createdAt,
    String? deliveryAddress,
    String? userId,
    String? paymentMethodId,
    String? driverName,
    String? driverPhone,
    double? driverLat,
    double? driverLng,
    String? trackingChatId,
  }) =>
      OrderModel(
        id: id ?? this.id,
        restaurantId: restaurantId ?? this.restaurantId,
        restaurantName: restaurantName ?? this.restaurantName,
        restaurantImageUrl: restaurantImageUrl ?? this.restaurantImageUrl,
        items: items ?? this.items,
        status: status ?? this.status,
        subtotal: subtotal ?? this.subtotal,
        deliveryFee: deliveryFee ?? this.deliveryFee,
        total: total ?? this.total,
        createdAt: createdAt ?? this.createdAt,
        deliveryAddress: deliveryAddress ?? this.deliveryAddress,
        userId: userId ?? this.userId,
        paymentMethodId: paymentMethodId ?? this.paymentMethodId,
        driverName: driverName ?? this.driverName,
        driverPhone: driverPhone ?? this.driverPhone,
        driverLat: driverLat ?? this.driverLat,
        driverLng: driverLng ?? this.driverLng,
        trackingChatId: trackingChatId ?? this.trackingChatId,
      );
}

// ── ChatMessage ───────────────────────────────────────────
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final MessageType type;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.type = MessageType.text,
  });

  bool isFromMe(String myId) => senderId == myId;
}

enum MessageType { text, image, location }

// ── UserProfile ───────────────────────────────────────────
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String? stripeCustomerId;
  final List<DeliveryAddress> addresses;
  final String? defaultAddressId;
  final List<PaymentMethod> paymentMethods;
  final String? defaultPaymentMethodId;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.stripeCustomerId,
    this.addresses = const [],
    this.defaultAddressId,
    this.paymentMethods = const [],
    this.defaultPaymentMethodId,
  });

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '??';

    final parts = trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return trimmed.length >= 2
        ? trimmed.substring(0, 2).toUpperCase()
        : trimmed.substring(0, 1).toUpperCase();
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? stripeCustomerId,
    List<DeliveryAddress>? addresses,
    String? defaultAddressId,
    List<PaymentMethod>? paymentMethods,
    String? defaultPaymentMethodId,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      addresses: addresses ?? this.addresses,
      defaultAddressId: defaultAddressId ?? this.defaultAddressId,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      defaultPaymentMethodId:
          defaultPaymentMethodId ?? this.defaultPaymentMethodId,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        avatarUrl: json['avatar_url'] as String?,
        stripeCustomerId: json['stripe_customer_id'] as String?,
        addresses: (json['addresses'] as List<dynamic>?)
                ?.map((item) => DeliveryAddress.fromJson(item as Map<String, dynamic>))
                .toList() ??
            const [],
        defaultAddressId: json['default_address_id'] as String?,
        paymentMethods: (json['payment_methods'] as List<dynamic>?)
                ?.map((item) => PaymentMethod.fromJson(item as Map<String, dynamic>))
                .toList() ??
            const [],
        defaultPaymentMethodId: json['default_payment_method_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
        'stripe_customer_id': stripeCustomerId,
        'addresses': addresses.map((address) => address.toJson()).toList(),
        'default_address_id': defaultAddressId,
        'payment_methods':
            paymentMethods.map((method) => method.toJson()).toList(),
        'default_payment_method_id': defaultPaymentMethodId,
      };
}

class DeliveryAddress {
  final String id;
  final String label;      // Home, Work, Other
  final String address;
  final double lat;
  final double lng;

  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.address,
    required this.lat,
    required this.lng,
  });

  String get icon => switch (label.toLowerCase()) {
        'home' => '🏠',
        'work' => '💼',
        _ => '📍',
      };

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) => DeliveryAddress(
        id: json['id'] as String,
        label: json['label'] as String,
        address: json['address'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'address': address,
        'lat': lat,
        'lng': lng,
      };
}

// ── PaymentMethod ─────────────────────────────────────────
enum PaymentMethodType { card, cash, wallet }

class PaymentMethod {
  final String id;
  final PaymentMethodType type;
  final String label;
  final String? last4;

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.label,
    this.last4,
  });

  String get icon => switch (type) {
        PaymentMethodType.card => '💳',
        PaymentMethodType.cash => '💵',
        PaymentMethodType.wallet => '👛',
      };

  String get displayLabel {
    if (last4 != null && last4!.isNotEmpty) {
      return '$label •••• $last4';
    }
    return label;
  }

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        id: json['id'] as String,
        type: _paymentMethodTypeFromString(json['type'] as String),
        label: json['label'] as String,
        last4: json['last4'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'label': label,
        'last4': last4,
      };
}

PaymentMethodType _paymentMethodTypeFromString(String value) {
  final normalized = value.trim().toLowerCase();
  return PaymentMethodType.values.firstWhere(
    (type) => type.name.toLowerCase() == normalized,
    orElse: () => PaymentMethodType.card,
  );
}