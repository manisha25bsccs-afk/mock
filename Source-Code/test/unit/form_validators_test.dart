import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/utils/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('fullName validates required and minimum length', () {
      expect(FormValidators.fullName(''), isNotNull);
      expect(FormValidators.fullName('A'), isNotNull);
      expect(FormValidators.fullName('Arjun Kumar'), isNull);
    });

    test('email validates format', () {
      expect(FormValidators.email(''), isNotNull);
      expect(FormValidators.email('not-an-email'), isNotNull);
      expect(FormValidators.email('user@domain.com'), isNull);
    });

    test('phone enforces 10 digits ignoring formatting', () {
      expect(FormValidators.phone(''), isNotNull);
      expect(FormValidators.phone('12345'), isNotNull);
      expect(FormValidators.phone('98765 43210'), isNull);
      expect(FormValidators.phone('+919876543210'), isNotNull);
    });

    test('loginPassword checks length >= 6', () {
      expect(FormValidators.loginPassword(''), isNotNull);
      expect(FormValidators.loginPassword('12345'), isNotNull);
      expect(FormValidators.loginPassword('123456'), isNull);
    });

    test('registerPassword checks length >= 8, letter, and digit', () {
      expect(FormValidators.registerPassword('short1'), isNotNull);
      expect(FormValidators.registerPassword('allletters'), isNotNull);
      expect(FormValidators.registerPassword('12345678'), isNotNull);
      expect(FormValidators.registerPassword('Groom123'), isNull);
    });

    test('confirmPassword checks equality', () {
      expect(FormValidators.confirmPassword('', 'Groom123'), isNotNull);
      expect(FormValidators.confirmPassword('Other123', 'Groom123'), isNotNull);
      expect(FormValidators.confirmPassword('Groom123', 'Groom123'), isNull);
    });
  });
}
