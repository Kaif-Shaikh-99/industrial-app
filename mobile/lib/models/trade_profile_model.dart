class TradeProfileModel {
  final String uid;
  final String companyName;
  final String abn;
  final String refrigerationLicence;
  final String workshopAddress;
  final bool isComplete;

  const TradeProfileModel({
    required this.uid,
    required this.companyName,
    required this.abn,
    required this.refrigerationLicence,
    required this.workshopAddress,
    this.isComplete = false,
  });

  factory TradeProfileModel.fromMap(Map<String, dynamic> map) {
    return TradeProfileModel(
      uid: map['uid'] as String,
      companyName: map['companyName'] as String? ?? '',
      abn: map['abn'] as String? ?? '',
      refrigerationLicence: map['refrigerationLicence'] as String? ?? '',
      workshopAddress: map['workshopAddress'] as String? ?? '',
      isComplete: map['isComplete'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'companyName': companyName,
      'abn': abn,
      'refrigerationLicence': refrigerationLicence,
      'workshopAddress': workshopAddress,
      'isComplete': isComplete,
    };
  }

  static bool isValidAbn(String value) {
    final digits = value.replaceAll(RegExp(r'\s'), '');

    if (!RegExp(r'^\d{11}$').hasMatch(digits)) {
      return false;
    }

    final numbers = digits.split('').map(int.parse).toList();

    // Subtract one from the first digit.
    numbers[0] -= 1;

    const weights = [10, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19];

    var sum = 0;

    for (var i = 0; i < numbers.length; i++) {
      sum += numbers[i] * weights[i];
    }

    return sum % 89 == 0;
  }

  bool get hasRequiredFields {
    return companyName.trim().isNotEmpty &&
        isValidAbn(abn) &&
        refrigerationLicence.trim().isNotEmpty &&
        workshopAddress.trim().isNotEmpty;
  }
}
