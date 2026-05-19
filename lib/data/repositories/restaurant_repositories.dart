import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../datasources/mock_restaurant_datasource.dart';
import '../models/restaurant_models.dart';
import '../services/firestore_cart_service.dart';
import '../services/firestore_order_service.dart';
import '../services/firestore_profile_service.dart';

// ── RestaurantRepository ──────────────────────────────────
abstract class RestaurantRepository {
  Future<List<MenuCategory>> getMenu(String restaurantId);
}

class RestaurantRepositoryImpl implements RestaurantRepository {
  final MockRestaurantDataSource _ds;
  RestaurantRepositoryImpl() : _ds = MockRestaurantDataSource();

  @override
  Future<List<MenuCategory>> getMenu(String restaurantId) =>
      _ds.fetchMenu(restaurantId);
}

// ── OrderRepository ───────────────────────────────────────
abstract class OrderRepository {
  Future<OrderModel> placeOrder(OrderModel order);
  Future<List<OrderModel>> getOrderHistory();
  Future<OrderModel?> getActiveOrder();
  Stream<OrderModel> trackOrder(String orderId);
  Stream<List<OrderModel>> watchOrderHistory();
}

class OrderRepositoryImpl implements OrderRepository {
  final FirestoreOrderService _service;

  OrderRepositoryImpl({FirestoreOrderService? service})
      : _service = service ?? FirestoreOrderService();

  @override
  Future<OrderModel> placeOrder(OrderModel order) => _service.placeOrder(order);

  @override
  Future<List<OrderModel>> getOrderHistory() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('User is not signed in');
    }
    return _service.getOrderHistory(userId);
  }

  @override
  Future<OrderModel?> getActiveOrder() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('User is not signed in');
    }
    return _service.getActiveOrder(userId);
  }

  @override
  Stream<OrderModel> trackOrder(String orderId) {
    return _service.trackOrder(orderId);
  }

  @override
  Stream<List<OrderModel>> watchOrderHistory() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('User is not signed in');
    }
    return _service.watchOrderHistory(userId);
  }
}

// ── CartRepository ───────────────────────────────────────
abstract class CartRepository {
  Future<void> saveCart(String userId, CartModel cart);
  Future<CartModel?> loadCart(String userId);
  Future<void> clearCart(String userId);
}

class CartRepositoryImpl implements CartRepository {
  final FirestoreCartService _service;

  CartRepositoryImpl({FirestoreCartService? service})
      : _service = service ?? FirestoreCartService();

  @override
  Future<void> saveCart(String userId, CartModel cart) =>
      _service.saveCart(userId, cart);

  @override
  Future<CartModel?> loadCart(String userId) => _service.loadCart(userId);

  @override
  Future<void> clearCart(String userId) => _service.clearCart(userId);
}

// ── ChatRepository ────────────────────────────────────────
abstract class ChatRepository {
  Stream<List<ChatMessage>> watchMessages(String chatId);
  Future<void> sendMessage(String chatId, ChatMessage message);
}

class ChatRepositoryImpl implements ChatRepository {
  final MockChatDataSource _ds;
  ChatRepositoryImpl() : _ds = MockChatDataSource();

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      _ds.watchMessages(chatId);

  @override
  Future<void> sendMessage(String chatId, ChatMessage message) =>
      _ds.sendMessage(chatId, message);
}

// ── ProfileRepository ─────────────────────────────────────
abstract class ProfileRepository {
  Future<UserProfile> getProfile({Source source = Source.server});
  Future<void> updateProfile(UserProfile profile);
}

class ProfileRepositoryImpl implements ProfileRepository {
  final FirestoreProfileService _service;

  ProfileRepositoryImpl({FirestoreProfileService? service})
      : _service = service ?? FirestoreProfileService();

  @override
  Future<UserProfile> getProfile({Source source = Source.server}) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('User is not signed in');
    }
    return _service.getProfile(userId, source: source);
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _service.updateProfile(profile);
  }
}