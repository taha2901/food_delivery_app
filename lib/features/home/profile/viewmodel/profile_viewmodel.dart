import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/data/repositories/restaurant_repositories.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileRepository _profileRepository;
  late final StreamSubscription<User?> _authSubscription;

  ProfileViewModel({ProfileRepository? profileRepository})
      : _profileRepository = profileRepository ?? ProfileRepositoryImpl() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        profile = null;
        isLoading = false;
        hasError = false;
        notifyListeners();
      } else {
        if (profile == null) {
          _loadProfile();
        }
      }
    });
  }

  bool isLoading = true;
  bool isSaving = false;
  bool hasError = false;
  UserProfile? profile;

  Future<void> init() async {
    if (!isLoading && profile != null) return;
    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    isLoading = true;
    hasError = false;
    notifyListeners();

    try {
      profile = await _profileRepository.getProfile(source: Source.server);
    } catch (_) {
      hasError = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProfile(UserProfile updatedProfile) async {
    if (profile == null) return;

    isSaving = true;
    hasError = false;
    notifyListeners();

    try {
      await _profileRepository.updateProfile(updatedProfile);
      profile = updatedProfile;
      try {
        profile = await _profileRepository.getProfile(source: Source.server);
      } catch (_) {
        // If server reload fails, keep the locally updated profile.
      }
    } catch (_) {
      hasError = true;
      rethrow;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateDefaultAddress(DeliveryAddress address) async {
    if (profile == null) {
      throw StateError('Profile data is not loaded yet.');
    }

    final existingAddresses = profile!.addresses;
    final updatedAddresses = [
      address,
      ...existingAddresses.where((item) => item.id != address.id),
    ];

    final updatedProfile = profile!.copyWith(
      addresses: updatedAddresses,
      defaultAddressId: address.id,
    );

    await saveProfile(updatedProfile);
  }

  Future<void> addOrUpdatePaymentMethod(
    PaymentMethod paymentMethod, {
    bool setAsDefault = false,
  }) async {
    if (profile == null) return;

    final updatedMethods = [
      paymentMethod,
      ...profile!.paymentMethods.where((item) => item.id != paymentMethod.id),
    ];

    final updatedProfile = profile!.copyWith(
      paymentMethods: updatedMethods,
      defaultPaymentMethodId:
          setAsDefault ? paymentMethod.id : profile!.defaultPaymentMethodId,
    );

    await saveProfile(updatedProfile);
  }

  Future<void> setDefaultPaymentMethod(String paymentMethodId) async {
    if (profile == null) return;
    if (!profile!.paymentMethods.any((item) => item.id == paymentMethodId)) {
      return;
    }

    final updatedProfile = profile!.copyWith(
      defaultPaymentMethodId: paymentMethodId,
    );

    await saveProfile(updatedProfile);
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
