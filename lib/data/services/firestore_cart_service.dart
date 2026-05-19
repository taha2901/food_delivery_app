import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant_models.dart';

class FirestoreCartService {
  FirestoreCartService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get cartsRef =>
      _firestore.collection('carts');

  Future<void> saveCart(String userId, CartModel cart) async {
    final cartDoc = cartsRef.doc(userId);
    await cartDoc.set(cart.toJson());
  }

  Future<CartModel?> loadCart(String userId) async {
    final snapshot = await cartsRef.doc(userId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return CartModel.fromJson(snapshot.data()!);
  }

  Future<void> clearCart(String userId) async {
    final cartDoc = cartsRef.doc(userId);
    await cartDoc.delete();
  }
}
