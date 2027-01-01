import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../../services/profile_service.dart';

// Profile service provider.
final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService();
});

// Fetch all users (admin access is enforced by Firestore rules).
final allUsersProvider = FutureProvider<List<UserModel>>((ref) {
  return ref.watch(profileServiceProvider).getAllUsers();
});

// Count active customers.
final activeCustomerCountProvider = FutureProvider<int>((ref) {
  return ref.watch(profileServiceProvider).getActiveCustomerCount();
});

// Count active warehouse staff.
final activeStaffCountProvider = FutureProvider<int>((ref) {
  return ref.watch(profileServiceProvider).getActiveStaffCount();
});
