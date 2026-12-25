
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../services/auth_service.dart';
import '../../../models/user_model.dart';

// Authentication service
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Monitor Firebase login/logout state
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Fetch the Firestore profile for the authenticated user.
// Refresh whenever the Firebase authentication state changes.
final userProfileProvider =
    FutureProvider.autoDispose.family<UserModel?, String>((ref, uid) async {
  final authState = ref.watch(authStateProvider);
  final currentUser = authState.valueOrNull;

  if (currentUser == null || currentUser.uid != uid) {
    return null;
  }

  return ref.watch(authServiceProvider).getUserProfile(uid);
});
