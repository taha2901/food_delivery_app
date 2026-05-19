import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, loading, authenticated, unauthenticated, failure }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;
  StreamSubscription<User?>? _authSubscription;
  bool _initialized = false;
  AuthStatus _status = AuthStatus.unknown;
  String? _errorMessage;
  User? _user;

  AuthViewModel({AuthRepository? repository}) : _repository = repository ?? FirebaseAuthRepository();

  AuthStatus get status => _status;
  bool get isInitialized => _initialized;
  String? get errorMessage => _errorMessage;
  String? get userId => _user?.uid;
  String? get userEmail => _user?.email;
  String? get userName => _user?.displayName;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> signIn({required String email, required String password}) async {
    _setLoading();
    try {
      final userCredential = await _repository.signIn(email, password);
      _user = userCredential.user;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.failure;
      _errorMessage = _firebaseErrorMessage(e);
    } catch (_) {
      _status = AuthStatus.failure;
      _errorMessage = 'Could not sign in. Please try again.';
    }
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _setLoading();
    try {
      final userCredential = await _repository.register(email, password, fullName);
      _user = userCredential.user;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.failure;
      _errorMessage = _firebaseErrorMessage(e);
    } catch (_) {
      _status = AuthStatus.failure;
      _errorMessage = 'Could not register. Please try again.';
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  void _handleAuthStateChanged(User? user) {
    _user = user;
    _status = user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    _errorMessage = null;
    notifyListeners();
  }

  void init() {
    if (_initialized) return;
    _initialized = true;
    _authSubscription = _repository.authStateChanges().listen(_handleAuthStateChanged);
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  String _firebaseErrorMessage(FirebaseAuthException exception) {
    return switch (exception.code) {
      'invalid-email' => 'البريد الإلكتروني غير صالح.',
      'user-disabled' => 'هذا الحساب معطل.',
      'user-not-found' => 'لا يوجد حساب بهذا البريد الإلكتروني.',
      'wrong-password' => 'كلمة المرور غير صحيحة.',
      'email-already-in-use' => 'البريد الإلكتروني مستخدم بالفعل.',
      'weak-password' => 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر.',
      'network-request-failed' => 'فشل الاتصال بالشبكة. تحقق من اتصالك بالإنترنت.',
      'operation-not-allowed' => 'هذه العملية غير مسموحة. يرجى الاتصال بالدعم.',
      'too-many-requests' => 'محاولات كثيرة جداً. يرجى المحاولة لاحقاً.',
      _ => exception.message ?? 'حدث خطأ أثناء المصادقة. حاول مرة أخرى.',
    };
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
