import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/user_model.dart';

void main() {
  final registrationDate = DateTime.utc(2026, 12, 25);

  final user = UserModel(
    uid: 'test-user-001',
    name: 'Test Customer',
    email: 'customer@example.com',
    role: UserRole.customer,
    accountStatus: AccountStatus.active,
    registrationDate: registrationDate,
    phone: '1234567890',
    contactInformation: 'Test Address',
  );

  group('UserModel tests', () {
    test('Serializes user data correctly', () {
      final map = user.toMap();

      expect(map['uid'], 'test-user-001');
      expect(map['name'], 'Test Customer');
      expect(map['email'], 'customer@example.com');
      expect(map['role'], 'customer');
      expect(map['accountStatus'], 'active');
      expect(map['phone'], '1234567890');
      expect(map['contactInformation'], 'Test Address');
      expect(map['registrationDate'], registrationDate.toIso8601String());
    });

    test('Deserializes user data correctly', () {
      final restored = UserModel.fromMap(user.toMap());

      expect(restored.uid, user.uid);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.role, UserRole.customer);
      expect(restored.accountStatus, AccountStatus.active);
      expect(restored.registrationDate, registrationDate);
      expect(restored.phone, user.phone);
      expect(restored.contactInformation, user.contactInformation);
    });

    test('Updates personal profile using copyWith', () {
      final updated = user.copyWith(
        name: 'Updated Customer',
        phone: '9876543210',
        contactInformation: 'Updated Address',
      );

      expect(updated.name, 'Updated Customer');
      expect(updated.phone, '9876543210');
      expect(updated.contactInformation, 'Updated Address');

      expect(updated.uid, user.uid);
      expect(updated.email, user.email);
      expect(updated.role, user.role);
      expect(updated.accountStatus, user.accountStatus);

      expect(user.name, 'Test Customer');
    });

    test('Supports warehouse role assignment', () {
      final updated = user.copyWith(role: UserRole.warehouse);

      expect(updated.role, UserRole.warehouse);
      expect(user.role, UserRole.customer);
    });

    test('Supports account suspension', () {
      final suspended = user.copyWith(accountStatus: AccountStatus.suspended);

      expect(suspended.accountStatus, AccountStatus.suspended);
    });

    test('Supports account reactivation', () {
      final suspended = user.copyWith(accountStatus: AccountStatus.suspended);

      final reactivated = suspended.copyWith(
        accountStatus: AccountStatus.active,
      );

      expect(reactivated.accountStatus, AccountStatus.active);
    });

    test('Invalid account status defaults to disabled', () {
      final map = user.toMap();
      map['accountStatus'] = 'unknown';

      final restored = UserModel.fromMap(map);

      expect(restored.accountStatus, AccountStatus.disabled);
    });

    test('Rejects invalid user roles', () {
      final map = user.toMap();
      map['role'] = 'invalid-role';

      expect(() => UserModel.fromMap(map), throwsA(isA<FormatException>()));
    });

    test('Supports all defined user roles', () {
      for (final role in UserRole.values) {
        final updated = user.copyWith(role: role);
        final restored = UserModel.fromMap(updated.toMap());

        expect(restored.role, role);
      }
    });

    test('Supports all defined account statuses', () {
      for (final status in AccountStatus.values) {
        final updated = user.copyWith(accountStatus: status);

        final restored = UserModel.fromMap(updated.toMap());

        expect(restored.accountStatus, status);
      }
    });
  });
}
