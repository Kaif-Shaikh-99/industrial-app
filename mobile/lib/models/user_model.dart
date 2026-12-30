enum UserRole { admin, customer, warehouse }

enum AccountStatus { active, disabled }

class UserModel {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final AccountStatus accountStatus;
  final DateTime registrationDate;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.accountStatus,
    required this.registrationDate,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      role: UserRole.values.firstWhere(
        (role) => role.name == map['role'],
        orElse: () =>
            throw FormatException('Invalid user role: ${map['role']}'),
      ),
      accountStatus: AccountStatus.values.firstWhere(
        (status) => status.name == map['accountStatus'],
        orElse: () => AccountStatus.disabled,
      ),
      registrationDate:
          DateTime.tryParse(map['registrationDate'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.name,
      'accountStatus': accountStatus.name,
      'registrationDate': registrationDate.toIso8601String(),
    };
  }
}
