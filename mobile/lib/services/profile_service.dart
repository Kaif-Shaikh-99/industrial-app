import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../models/user_model.dart';
import '../models/trade_profile_model.dart';

class ProfileService {
  final FirebaseFirestore _firestore;

  ProfileService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Get a user's personal profile.
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists || doc.data() == null) return null;

    return UserModel.fromMap(doc.data()!);
  }

  // Get all users. Admin-only access is enforced by Firestore rules.
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _firestore.collection('users').get();

    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
  }

  // Update only editable personal information.
  Future<void> updatePersonalProfile({
    required String uid,
    required String name,
    String? phone,
    String? contactInformation,
  }) async {
    final trimmedName = name.trim();

    if (trimmedName.length < 2) {
      throw ArgumentError('Name must contain at least 2 characters.');
    }

    await _firestore.collection('users').doc(uid).update({
      'name': trimmedName,
      'phone': phone?.trim() ?? '',
      'contactInformation': contactInformation?.trim() ?? '',
    });
  }

  // Get a customer's trade profile.
  Future<TradeProfileModel?> getTradeProfile(String uid) async {
    final doc = await _firestore.collection('tradeProfiles').doc(uid).get();

    if (!doc.exists || doc.data() == null) return null;

    return TradeProfileModel.fromMap(doc.data()!);
  }

  // Create or update a trade profile.
  Future<void> saveTradeProfile(TradeProfileModel profile) async {
    final data = profile.toMap();

    data['companyName'] = profile.companyName.trim();
    data['abn'] = profile.abn.replaceAll(RegExp(r'\s'), '');
    data['refrigerationLicence'] = profile.refrigerationLicence.trim();
    data['workshopAddress'] = profile.workshopAddress.trim();
    data['isComplete'] = profile.hasRequiredFields;

    await _firestore
        .collection('tradeProfiles')
        .doc(profile.uid)
        .set(data, SetOptions(merge: true));
  }

  // Count active customers.
  Future<int> getActiveCustomerCount() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'customer')
        .where('accountStatus', isEqualTo: 'active')
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  // Count active warehouse staff.
  Future<int> getActiveStaffCount() async {
    final snapshot = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'warehouse')
        .where('accountStatus', isEqualTo: 'active')
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  // Update a user's role and/or account status.
  // Firestore rules enforce admin-only access.
  Future<void> updateUserManagement({
    required String uid,
    UserRole? role,
    AccountStatus? accountStatus,
  }) async {
    final updates = <String, dynamic>{};

    if (role != null) {
      if (role == UserRole.admin) {
        throw ArgumentError('Admin role assignment is not allowed.');
      }
      updates['role'] = role.name;
    }

    if (accountStatus != null) {
      updates['accountStatus'] = accountStatus.name;
    }

    if (updates.isEmpty) {
      throw ArgumentError('No changes provided.');
    }

    await _firestore.collection('users').doc(uid).update(updates);
  }

  // Onboard an existing Firebase Authentication account as warehouse staff.
  Future<void> onboardWarehouseStaff({
    required String uid,
    required String name,
  }) async {
    final trimmedUid = uid.trim();
    final trimmedName = name.trim();

    if (trimmedUid.isEmpty) {
      throw ArgumentError('Authentication UID is required.');
    }

    if (trimmedName.length < 2 || trimmedName.length > 100) {
      throw ArgumentError('Name must contain 2 to 100 characters.');
    }

    final callable = FirebaseFunctions.instanceFor(
      region: 'us-central1',
    ).httpsCallable('onboardWarehouseStaff');

    await callable.call({'uid': trimmedUid, 'name': trimmedName});
  }
}
