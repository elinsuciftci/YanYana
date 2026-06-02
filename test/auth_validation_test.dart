import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/core/utils/app_utils.dart';

void main() {
  group('AppUtils email validation', () {
    test('rejects invalid email', () {
      expect(AppUtils.validateEmailField('invalid'), isNotNull);
      expect(AppUtils.validateEmailField(''), isNotNull);
    });

    test('accepts valid email', () {
      expect(AppUtils.validateEmailField('user@test.com'), isNull);
    });
  });

  group('AppUtils login password', () {
    test('requires minimum 8 characters', () {
      expect(AppUtils.validateLoginPassword('1234567'), isNotNull);
    });

    test('accepts valid login password without symbol rule', () {
      expect(AppUtils.validateLoginPassword('password123'), isNull);
    });
  });

  group('AppUtils register password', () {
    test('requires uppercase letter', () {
      expect(
        AppUtils.validateRegisterPassword('password1!'),
        equals('Şifre en az bir büyük harf içermelidir'),
      );
    });

    test('requires symbol', () {
      expect(
        AppUtils.validateRegisterPassword('Password1'),
        equals('Şifre en az bir sembol içermelidir (!@#\$ vb.)'),
      );
    });

    test('requires digit', () {
      expect(
        AppUtils.validateRegisterPassword('Password!'),
        equals('Şifre en az bir rakam içermelidir'),
      );
    });

    test('accepts strong password', () {
      expect(AppUtils.validateRegisterPassword('Password1!'), isNull);
    });
  });

  group('AppUtils business validation', () {
    test('business name too short fails', () {
      expect(AppUtils.validateBusinessName('A'), isNotNull);
    });

    test('business address too short fails', () {
      expect(AppUtils.validateBusinessAddress('kısa'), isNotNull);
    });

    test('invalid phone fails', () {
      expect(AppUtils.validateBusinessPhone('abc'), isNotNull);
    });

    test('valid phone passes', () {
      expect(AppUtils.validateBusinessPhone('+90 555 123 4567'), isNull);
    });
  });
}
