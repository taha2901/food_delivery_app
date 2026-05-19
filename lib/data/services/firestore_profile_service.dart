import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/restaurant_models.dart';

class FirestoreProfileService {
  FirestoreProfileService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get profilesRef =>
      _firestore.collection('user_profiles');

  Future<UserProfile> getProfile(String userId, {Source source = Source.server}) async {
    final doc = await profilesRef.doc(userId).get(GetOptions(source: source));

    if (!doc.exists || doc.data() == null) {
      final user = _auth.currentUser;
      if (user == null) {
        throw StateError('User is not signed in');
      }

      final defaultProfile = UserProfile(
        id: user.uid,
        name: user.displayName ?? 'Guest User',
        email: user.email ?? '',
        phone: '',
        avatarUrl: user.photoURL,
        stripeCustomerId: null,
        addresses: [],
      );

      await profilesRef.doc(userId).set(defaultProfile.toJson());
      return defaultProfile;
    }

    return UserProfile.fromJson({
      ...doc.data()!,
      'id': doc.id,
    });
  }

  Future<void> updateProfile(UserProfile profile) async {
    await profilesRef.doc(profile.id).set(profile.toJson(), SetOptions(merge: true));
  }
}
