import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/data/repositories/restaurant_repositories.dart';

class OrdersViewModel extends ChangeNotifier {
  final OrderRepository _orderRepository;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;
  late final StreamSubscription<User?> _authSubscription;

  OrdersViewModel({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepositoryImpl() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        activeOrder = null;
        activeOrders = [];
        pastOrders = [];
        isLoading = false;
        hasError = false;
        _ordersSubscription?.cancel();
        _ordersSubscription = null;
        notifyListeners();
      } else {
        if (_ordersSubscription == null) {
          _subscribeToOrderUpdates();
        }
      }
    });
  }

  bool isLoading = true;
  bool hasError = false;
  OrderModel? activeOrder;
  List<OrderModel> activeOrders = [];
  List<OrderModel> pastOrders = [];

  bool get hasActiveOrder => activeOrder != null;
  bool get hasActiveOrders => activeOrders.isNotEmpty;

  void init() {
    if (_ordersSubscription != null) return;
    _subscribeToOrderUpdates();
  }

  Future<void> refresh() async {
    isLoading = true;
    hasError = false;
    notifyListeners();

    try {
      final history = await _orderRepository.getOrderHistory();
      _updateOrderLists(history);
    } catch (_) {
      hasError = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToOrderUpdates() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      hasError = true;
      isLoading = false;
      notifyListeners();
      return;
    }

    isLoading = true;
    hasError = false;
    notifyListeners();

    _ordersSubscription = _orderRepository.watchOrderHistory().listen(
      (history) {
        _updateOrderLists(history);
      },
      onError: (_) {
        hasError = true;
        notifyListeners();
      },
    );
  }

  void _updateOrderLists(List<OrderModel> history) {
    activeOrders = history
        .where((order) =>
            order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    pastOrders = history
        .where((order) =>
            order.status == OrderStatus.delivered ||
            order.status == OrderStatus.cancelled)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    activeOrder = activeOrders.isNotEmpty ? activeOrders.first : null;
    isLoading = false;
    hasError = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _ordersSubscription?.cancel();
    super.dispose();
  }

  Stream<OrderModel> trackOrder(String orderId) =>
      _orderRepository.trackOrder(orderId);
}
