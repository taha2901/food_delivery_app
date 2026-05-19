import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/restaurant_models.dart';

class FirestoreOrderService {
  FirestoreOrderService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get ordersRef =>
      _firestore.collection('orders');

  Future<OrderModel> placeOrder(OrderModel order) async {
    final orderId = order.id.isEmpty ? ordersRef.doc().id : order.id;
    final userId = _auth.currentUser?.uid;
    final orderToSave = order.copyWith(
      id: orderId,
      userId: userId,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      trackingChatId: order.trackingChatId ?? orderId,
    );

    await ordersRef.doc(orderId).set(orderToSave.toJson());
    return orderToSave;
  }

  Future<List<OrderModel>> getOrderHistory(String userId) async {
    final querySnapshot = await ordersRef.where('user_id', isEqualTo: userId).get();

    final orders = querySnapshot.docs
        .map((doc) => OrderModel.fromJson({
              ...doc.data(),
              'id': doc.id,
            }))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<OrderModel?> getActiveOrder(String userId) async {
    final querySnapshot = await ordersRef.where('user_id', isEqualTo: userId).get();

    final activeStatuses = {
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
    };

    final activeOrders = querySnapshot.docs
        .map((doc) => OrderModel.fromJson({
              ...doc.data(),
              'id': doc.id,
            }))
        .where((order) => activeStatuses.contains(order.status))
        .toList();

    if (activeOrders.isEmpty) return null;

    activeOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return activeOrders.first;
  }

  Stream<List<OrderModel>> watchOrderHistory(String userId) {
    return ordersRef.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromJson({
                    ...doc.data(),
                    'id': doc.id,
                  }))
              .toList(),
        );
  }

  Stream<OrderModel> trackOrder(String orderId) {
    return ordersRef.doc(orderId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        throw StateError('Order not found');
      }
      return OrderModel.fromJson({
        ...data,
        'id': snapshot.id,
      });
    });
  }
}
