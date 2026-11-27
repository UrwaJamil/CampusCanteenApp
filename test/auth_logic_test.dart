import 'package:flutter_test/flutter_test.dart';

import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/validators.dart';

void main() {
  group('AuthService phone → pseudo email', () {
    const email = '923001234567@smartcanteen.app';

    test('local and international formats give the same email', () {
      expect(AuthService.phoneToEmail('03001234567'), email);
      expect(AuthService.phoneToEmail('+923001234567'), email);
      expect(AuthService.phoneToEmail('+92 300-1234567'), email);
      expect(AuthService.phoneToEmail('0300 123 4567'), email);
    });

    test('normalizePhone returns +92 form', () {
      expect(AuthService.normalizePhone('0300-1234567'), '+923001234567');
    });
  });

  group('Validators', () {
    test('phone', () {
      expect(Validators.phone('03001234567'), isNull);
      expect(Validators.phone('+923001234567'), isNull);
      expect(Validators.phone('0300 123-4567'), isNull);
      expect(Validators.phone('+92300 1234567'), isNull);
      // The Figma hint "+923000 0000000" has 13 digits, one too many.
      expect(Validators.phone('+923000 1234567'), AppStrings.invalidPhone);
      expect(Validators.phone('923001234567'), isNull);
      expect(Validators.phone('0300123456'), AppStrings.invalidPhone);
      expect(Validators.phone('04001234567'), AppStrings.invalidPhone);
      expect(
        Validators.phone(''),
        AppStrings.fieldRequired(AppStrings.phoneLabel),
      );
    });

    test('password', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), AppStrings.passwordTooShort);
    });

    test('required', () {
      final v = Validators.required('City');
      expect(v('  '), 'City is required');
      expect(v('Lahore'), isNull);
    });
  });
}
