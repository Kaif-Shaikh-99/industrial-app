import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/trade_profile_model.dart';

void main() {
  const validProfile = TradeProfileModel(
    uid: 'test-customer-001',
    companyName: 'Test Refrigeration Company',
    abn: '51824753556',
    refrigerationLicence: 'LIC-TEST-001',
    workshopAddress: 'Test Workshop Address',
    isComplete: true,
  );

  group('ABN validation tests', () {
    test('Accepts valid ABN checksum', () {
      expect(TradeProfileModel.isValidAbn('51824753556'), isTrue);
    });

    test('Accepts valid ABN containing spaces', () {
      expect(TradeProfileModel.isValidAbn('51 824 753 556'), isTrue);
    });

    test('Rejects invalid ABN checksum', () {
      expect(TradeProfileModel.isValidAbn('51824753557'), isFalse);
    });

    test('Rejects short ABN', () {
      expect(TradeProfileModel.isValidAbn('12345'), isFalse);
    });

    test('Rejects long ABN', () {
      expect(TradeProfileModel.isValidAbn('123456789012'), isFalse);
    });

    test('Rejects alphabetic characters', () {
      expect(TradeProfileModel.isValidAbn('ABC24753556'), isFalse);
    });

    test('Rejects empty ABN', () {
      expect(TradeProfileModel.isValidAbn(''), isFalse);
    });
  });

  group('Trade profile tests', () {
    test('Valid profile contains all required fields', () {
      expect(validProfile.hasRequiredFields, isTrue);
      expect(validProfile.isComplete, isTrue);
    });

    test('Rejects missing company name', () {
      final map = validProfile.toMap();
      map['companyName'] = '';

      final profile = TradeProfileModel.fromMap(map);

      expect(profile.hasRequiredFields, isFalse);
    });

    test('Rejects whitespace-only company name', () {
      final map = validProfile.toMap();
      map['companyName'] = '   ';

      final profile = TradeProfileModel.fromMap(map);

      expect(profile.hasRequiredFields, isFalse);
    });

    test('Rejects missing refrigeration licence', () {
      final map = validProfile.toMap();
      map['refrigerationLicence'] = '';

      final profile = TradeProfileModel.fromMap(map);

      expect(profile.hasRequiredFields, isFalse);
    });

    test('Rejects missing workshop address', () {
      final map = validProfile.toMap();
      map['workshopAddress'] = '';

      final profile = TradeProfileModel.fromMap(map);

      expect(profile.hasRequiredFields, isFalse);
    });

    test('Rejects profile containing invalid ABN', () {
      final map = validProfile.toMap();
      map['abn'] = '12345678901';

      final profile = TradeProfileModel.fromMap(map);

      expect(profile.hasRequiredFields, isFalse);
    });

    test('Serializes trade profile correctly', () {
      final map = validProfile.toMap();

      expect(map['uid'], validProfile.uid);
      expect(map['companyName'], validProfile.companyName);
      expect(map['abn'], validProfile.abn);
      expect(map['refrigerationLicence'], validProfile.refrigerationLicence);
      expect(map['workshopAddress'], validProfile.workshopAddress);
      expect(map['isComplete'], isTrue);
    });

    test('Deserializes trade profile correctly', () {
      final restored = TradeProfileModel.fromMap(validProfile.toMap());

      expect(restored.uid, validProfile.uid);
      expect(restored.companyName, validProfile.companyName);
      expect(restored.abn, validProfile.abn);
      expect(restored.refrigerationLicence, validProfile.refrigerationLicence);
      expect(restored.workshopAddress, validProfile.workshopAddress);
      expect(restored.isComplete, isTrue);
    });

    test('Missing optional map fields use safe defaults', () {
      final profile = TradeProfileModel.fromMap({'uid': 'test-user'});

      expect(profile.companyName, isEmpty);
      expect(profile.abn, isEmpty);
      expect(profile.refrigerationLicence, isEmpty);
      expect(profile.workshopAddress, isEmpty);
      expect(profile.isComplete, isFalse);
      expect(profile.hasRequiredFields, isFalse);
    });
  });
}
