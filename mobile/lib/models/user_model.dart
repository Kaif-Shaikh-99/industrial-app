enum UserRole { admin, customer, warehouse }

enum AccountStatus { active, disabled, suspended }

class UserModel {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final AccountStatus accountStatus;
  final DateTime registrationDate;

  // Week 2 personal profile fields
  final String? phone;
  final String? contactInformation;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.accountStatus,
    required this.registrationDate,
    this.phone,
    this.contactInformation,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawDate = map['registrationDate'];

    DateTime registrationDate;

    if (rawDate is DateTime) {
      registrationDate = rawDate;
    } else if (rawDate is String) {
      registrationDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      registrationDate = DateTime.now();
    }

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

      registrationDate: registrationDate,
      phone: map['phone'] as String?,
      contactInformation: map['contactInformation'] as String?,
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
      if (phone != null) 'phone': phone,
      if (contactInformation != null) 'contactInformation': contactInformation,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? contactInformation,
    UserRole? role,
    AccountStatus? accountStatus,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      role: role ?? this.role,
      accountStatus: accountStatus ?? this.accountStatus,
      registrationDate: registrationDate,
      phone: phone ?? this.phone,
      contactInformation: contactInformation ?? this.contactInformation,
    );
  }
}
