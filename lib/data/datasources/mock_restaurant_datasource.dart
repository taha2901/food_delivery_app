import '../models/restaurant_models.dart';

// ─────────────────────────────────────────────────────────
// MockRestaurantDataSource
// ─────────────────────────────────────────────────────────
class MockRestaurantDataSource {
  static const _delay = Duration(milliseconds: 600);

  Future<List<MenuCategory>> fetchMenu(String restaurantId) async {
    await Future.delayed(_delay);
    return _buildMenu();
  }
}

// ─────────────────────────────────────────────────────────
// MockOrderDataSource
// ─────────────────────────────────────────────────────────
class MockOrderDataSource {
  static const _delay = Duration(milliseconds: 700);

  Future<OrderModel> placeOrder(OrderModel order) async {
    await Future.delayed(_delay);
    final chatId = order.trackingChatId ??
        (order.id.isNotEmpty ? order.id : 'chat_${DateTime.now().millisecondsSinceEpoch}');
    final confirmedOrder = order.copyWith(
      status: OrderStatus.confirmed,
      trackingChatId: chatId,
    );
    return confirmedOrder;
  }

  Future<List<OrderModel>> fetchOrderHistory() async {
    await Future.delayed(_delay);
    return _mockOrders;
  }

  Future<OrderModel> fetchActiveOrder() async {
    await Future.delayed(_delay);
    return _mockActiveOrder;
  }

  /// Simulates driver moving — لما تضيف Firebase هتستبدلها بـ Firestore stream
  Stream<OrderModel> trackOrder(String orderId) async* {
    final statuses = [
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
    ];
    double lat = 30.0444;
    double lng = 31.2357;
    for (final status in statuses) {
      await Future.delayed(const Duration(seconds: 3));
      lat += 0.002;
      lng += 0.001;
      yield _mockActiveOrder.copyWith(status: status, driverLat: lat, driverLng: lng);
    }
  }
}

// ─────────────────────────────────────────────────────────
// MockChatDataSource
// ─────────────────────────────────────────────────────────
class MockChatDataSource {
  /// Simulates real-time stream — استبدلها بـ Firestore snapshots
  Stream<List<ChatMessage>> watchMessages(String chatId) async* {
    yield _initialMessages;
    await Future.delayed(const Duration(seconds: 4));
    yield [
      ..._initialMessages,
      ChatMessage(
        id: 'msg_auto',
        senderId: 'driver_1',
        senderName: 'Ahmed',
        content: "I'm at your building now! 🏠",
        timestamp: DateTime.now(),
      ),
    ];
  }

  Future<void> sendMessage(String chatId, ChatMessage message) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // POST to Firebase / API
  }
}

// ─────────────────────────────────────────────────────────
// MockProfileDataSource
// ─────────────────────────────────────────────────────────
class MockProfileDataSource {
  Future<UserProfile> fetchProfile() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockProfile;
  }

  Future<void> updateProfile(UserProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}

// ══════════════════════════════════════════════════════════
// Static Mock Data
// ══════════════════════════════════════════════════════════

List<MenuCategory> _buildMenu() => [
      const MenuCategory(
        id: 'popular',
        name: '🔥 Most Popular',
        items: [
          MenuItem(
            id: 'item_1',
            categoryId: 'popular',
            name: 'Classic Smash Burger',
            description: 'Double smash patty, cheddar, caramelized onions, secret sauce',
            imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
            price: 12.99,
            isAvailable: true,
            isPopular: true,
          ),
          MenuItem(
            id: 'item_2',
            categoryId: 'popular',
            name: 'Truffle Fries',
            description: 'Crispy fries, truffle oil, parmesan, fresh herbs',
            imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400',
            price: 6.99,
            isAvailable: true,
            isPopular: true,
          ),
          MenuItem(
            id: 'item_3',
            categoryId: 'popular',
            name: 'Chicken Wings (10pc)',
            description: 'Crispy wings with your choice of sauce: BBQ, Buffalo, Honey Garlic',
            imageUrl: 'https://images.unsplash.com/photo-1569058242253-92a9c755a0ec?w=400',
            price: 14.99,
            isAvailable: true,
            isPopular: true,
          ),
        ],
      ),
      const MenuCategory(
        id: 'burgers',
        name: '🍔 Burgers',
        items: [
          MenuItem(
            id: 'item_4',
            categoryId: 'burgers',
            name: 'BBQ Bacon Burger',
            description: 'Beef patty, bacon, BBQ sauce, crispy onions, pickles',
            imageUrl: 'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400',
            price: 14.99,
            isAvailable: true,
          ),
          MenuItem(
            id: 'item_5',
            categoryId: 'burgers',
            name: 'Veggie Burger',
            description: 'Plant-based patty, avocado, tomato, lettuce, vegan mayo',
            imageUrl: 'https://images.unsplash.com/photo-1520072959219-c595dc870360?w=400',
            price: 11.99,
            isAvailable: true,
            isVeg: true,
          ),
          MenuItem(
            id: 'item_6',
            categoryId: 'burgers',
            name: 'Double Stack Burger',
            description: 'Two beef patties, double cheese, lettuce, tomato, mustard',
            imageUrl: 'https://images.unsplash.com/photo-1561758033-d89a9ad46330?w=400',
            price: 16.99,
            isAvailable: false,
            discountedPrice: 13.99,
          ),
        ],
      ),
      const MenuCategory(
        id: 'sides',
        name: '🍟 Sides',
        items: [
          MenuItem(
            id: 'item_7',
            categoryId: 'sides',
            name: 'Classic Fries',
            description: 'Golden crispy fries with ketchup',
            imageUrl: 'https://images.unsplash.com/photo-1576107232684-1279f390859f?w=400',
            price: 3.99,
            isAvailable: true,
          ),
          MenuItem(
            id: 'item_8',
            categoryId: 'sides',
            name: 'Onion Rings',
            description: 'Beer-battered onion rings with ranch dip',
            imageUrl: 'https://images.unsplash.com/photo-1598679253544-2c97992403ea?w=400',
            price: 4.99,
            isAvailable: true,
          ),
        ],
      ),
      const MenuCategory(
        id: 'drinks',
        name: '🧃 Drinks',
        items: [
          MenuItem(
            id: 'item_9',
            categoryId: 'drinks',
            name: 'Fresh Lemonade',
            description: 'Freshly squeezed lemonade with mint',
            imageUrl: 'https://images.unsplash.com/photo-1621263764928-df1444c5e859?w=400',
            price: 3.49,
            isAvailable: true,
            isVeg: true,
          ),
          MenuItem(
            id: 'item_10',
            categoryId: 'drinks',
            name: 'Chocolate Milkshake',
            description: 'Thick creamy milkshake with whipped cream',
            imageUrl: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=400',
            price: 5.99,
            isAvailable: true,
          ),
        ],
      ),
    ];

// ── Mock Orders ───────────────────────────────────────────
final _mockActiveOrder = OrderModel(
  id: 'order_active',
  restaurantId: 'r1',
  restaurantName: 'Burger Craft',
  restaurantImageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
  items: [
    CartItem(item: _buildMenu()[0].items[0], quantity: 2),
    CartItem(item: _buildMenu()[0].items[1], quantity: 1),
  ],
  status: OrderStatus.preparing,
  subtotal: 32.97,
  deliveryFee: 0,
  total: 32.97,
  createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
  deliveryAddress: '123 Main Street, Apt 4B',
  driverName: 'Ahmed Mohamed',
  driverPhone: '+20 100 123 4567',
  driverLat: 30.0444,
  driverLng: 31.2357,
  trackingChatId: 'chat_order_active',
);

final _mockOrders = [
  _mockActiveOrder,
  OrderModel(
    id: 'order_1',
    restaurantId: 'r2',
    restaurantName: 'Pizza Roma',
    restaurantImageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
    items: [CartItem(item: _buildMenu()[1].items[0], quantity: 1)],
    status: OrderStatus.delivered,
    subtotal: 14.99,
    deliveryFee: 1.99,
    total: 16.98,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    deliveryAddress: '123 Main Street, Apt 4B',
  ),
  OrderModel(
    id: 'order_2',
    restaurantId: 'r3',
    restaurantName: 'Tokyo Garden',
    restaurantImageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
    items: [CartItem(item: _buildMenu()[0].items[2], quantity: 2)],
    status: OrderStatus.delivered,
    subtotal: 29.98,
    deliveryFee: 2.99,
    total: 32.97,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    deliveryAddress: '123 Main Street, Apt 4B',
  ),
];

// ── Mock Chat ─────────────────────────────────────────────
final _initialMessages = [
  ChatMessage(
    id: 'msg_1',
    senderId: 'driver_1',
    senderName: 'Ahmed',
    content: 'Hi! I picked up your order 🛵',
    timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    isRead: true,
  ),
  ChatMessage(
    id: 'msg_2',
    senderId: 'user_me',
    senderName: 'Me',
    content: 'Great! How long will it take?',
    timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
    isRead: true,
  ),
  ChatMessage(
    id: 'msg_3',
    senderId: 'driver_1',
    senderName: 'Ahmed',
    content: 'About 10 minutes, traffic is light today 😊',
    timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
    isRead: true,
  ),
];

// ── Mock Profile ──────────────────────────────────────────
const _mockProfile = UserProfile(
  id: 'user_me',
  name: 'Omar Hassan',
  email: 'omar.hassan@email.com',
  phone: '+20 101 234 5678',
  addresses: [
    DeliveryAddress(
      id: 'addr_1',
      label: 'Home',
      address: '123 Main Street, Apt 4B, Cairo',
      lat: 30.0444,
      lng: 31.2357,
    ),
    DeliveryAddress(
      id: 'addr_2',
      label: 'Work',
      address: '456 Business Tower, Floor 3, Giza',
      lat: 30.0131,
      lng: 31.2089,
    ),
  ],
  defaultAddressId: 'addr_1',
  paymentMethods: [
    PaymentMethod(
      id: 'pm_1',
      type: PaymentMethodType.card,
      label: 'Visa',
      last4: '4242',
    ),
  ],
  defaultPaymentMethodId: 'pm_1',
);