import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Stream<User?> authStateChanges();
  Future<UserCredential> signIn(String email, String password);
  Future<UserCredential> register(String email, String password, String fullName);
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(), 
        password: password.trim(),
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'network-request-failed',
        message: 'خطأ في الاتصال بالشبكة: $e',
      );
    }
  }

  @override
  Future<UserCredential> register(String email, String password, String fullName) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      if (credential.user != null && fullName.trim().isNotEmpty) {
        await credential.user!.updateDisplayName(fullName.trim());
        await credential.user!.reload();
      }
      return credential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'network-request-failed',
        message: 'خطأ في الاتصال بالشبكة: $e',
      );
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
