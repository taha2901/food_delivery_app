import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/data/repositories/restaurant_repositories.dart';

class CartViewModel extends ChangeNotifier {
  final OrderRepository _orderRepository;
  final CartRepository _cartRepository;
  late final StreamSubscription<User?> _authSubscription;

  CartViewModel({OrderRepository? orderRepository, CartRepository? cartRepository})
      : _orderRepository = orderRepository ?? OrderRepositoryImpl(),
        _cartRepository = cartRepository ?? CartRepositoryImpl() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        if (user == null) {
          clearCart(persist: false, notify: true);
        } else {
          loadCartForUser(user.uid);
        }
      },
    );
  }

  String? restaurantId;
  String? restaurantName;
  final List<CartItem> items = [];
  bool isCheckoutLoading = false;
  String? checkoutErrorMessage;

  bool get isEmpty => items.isEmpty;
  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => items.isEmpty ? 0.0 : 3.99;
  String get subtotalLabel => '\$${subtotal.toStringAsFixed(2)}';
  String get deliveryFeeLabel => deliveryFee == 0 ? 'Free' : '\$${deliveryFee.toStringAsFixed(2)}';
  String get totalLabel {
    final total = subtotal + deliveryFee;
    return '\$${total.toStringAsFixed(2)}';
  }

  Future<void> loadCartForUser(String userId) async {
    final savedCart = await _cartRepository.loadCart(userId);
    if (savedCart == null) {
      clearCart(persist: false, notify: true);
      return;
    }

    restaurantId = savedCart.restaurantId;
    restaurantName = savedCart.restaurantName;
    items
      ..clear()
      ..addAll(savedCart.items);
    notifyListeners();
  }

  void addItem(MenuItem item, String restaurantId, String restaurantName) {
    if (this.restaurantId != null && this.restaurantId != restaurantId) {
      clearCart();
    }

    this.restaurantId = restaurantId;
    this.restaurantName = restaurantName;

    final existing = items.firstWhere(
      (cartItem) => cartItem.item.id == item.id,
      orElse: () => CartItem(item: item, quantity: 0),
    );

    if (existing.quantity == 0) {
      items.add(CartItem(item: item, quantity: 1));
    } else {
      existing.quantity += 1;
    }
    notifyListeners();
    _persistCart();
  }

  void removeItem(String itemId) {
    final index = items.indexWhere((cartItem) => cartItem.item.id == itemId);
    if (index == -1) return;

    if (items[index].quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index].quantity -= 1;
    }
    notifyListeners();
    _persistCart();
  }

  void updateItemQuantity(String itemId, int quantity) {
    final index = items.indexWhere((cartItem) => cartItem.item.id == itemId);
    if (index == -1) return;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index].quantity = quantity;
    }
    notifyListeners();
    _persistCart();
  }

  void deleteItem(String itemId) {
    items.removeWhere((item) => item.item.id == itemId);
    notifyListeners();
    _persistCart();
  }

  void clearCart({bool notify = true, bool persist = true}) {
    items.clear();
    restaurantId = null;
    restaurantName = null;
    if (notify) notifyListeners();
    if (persist) _persistCart();
  }

  int quantityOf(String itemId) {
    return items.firstWhere(
      (cartItem) => cartItem.item.id == itemId,
      orElse: () => CartItem(item: MenuItem(id: '', categoryId: '', name: '', description: '', imageUrl: '', price: 0.0, isAvailable: false), quantity: 0),
    ).quantity;
  }

  Future<bool> placeOrder({String? paymentMethodId}) async {
    if (items.isEmpty || restaurantId == null || restaurantName == null) {
      checkoutErrorMessage = 'Cart is empty or restaurant is missing.';
      notifyListeners();
      return false;
    }

    isCheckoutLoading = true;
    checkoutErrorMessage = null;
    notifyListeners();

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        checkoutErrorMessage = 'User is not signed in. Please log in and try again.';
        isCheckoutLoading = false;
        notifyListeners();
        return false;
      }

      final order = OrderModel(
        id: '',
        restaurantId: restaurantId!,
        restaurantName: restaurantName!,
        restaurantImageUrl: '',
        items: List<CartItem>.from(items),
        status: OrderStatus.pending,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: subtotal + deliveryFee,
        createdAt: DateTime.now(),
        deliveryAddress: '123 Main Street',
        userId: userId,
        paymentMethodId: paymentMethodId,
      );

      await _orderRepository.placeOrder(order);
      clearCart();
      isCheckoutLoading = false;
      notifyListeners();
      return true;
    } catch (error) {
      checkoutErrorMessage = error.toString();
      isCheckoutLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _persistCart() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    if (items.isEmpty) {
      await _cartRepository.clearCart(userId);
    } else {
      final cart = CartModel(
        userId: userId,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        items: List<CartItem>.from(items),
      );
      await _cartRepository.saveCart(userId, cart);
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
