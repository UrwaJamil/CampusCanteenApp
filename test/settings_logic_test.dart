import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/models/address_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/validators.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  group('Password validators', () {
    test('current: required only', () {
      expect(
        Validators.currentPassword(''),
        AppStrings.fieldRequired(AppStrings.currentPassword),
      );
      expect(Validators.currentPassword(null), isNotNull);
      expect(Validators.currentPassword('x'), isNull);
    });

    test('new: required, min 6, different from current', () {
      expect(
        Validators.newPassword('', 'old123'),
        AppStrings.fieldRequired(AppStrings.newPassword),
      );
      expect(
        Validators.newPassword('abc12', 'old123'),
        AppStrings.passwordTooShort,
      );
      expect(
        Validators.newPassword('old123', 'old123'),
        AppStrings.newPasswordSameAsCurrent,
      );
      expect(Validators.newPassword('new123', 'old123'), isNull);
      expect(Validators.newPassword('abcdef', ''), isNull);
    });

    test('confirm: required, equal to new', () {
      expect(
        Validators.confirmPassword('', 'new123'),
        AppStrings.fieldRequired(AppStrings.confirmNewPassword),
      );
      expect(
        Validators.confirmPassword('new124', 'new123'),
        AppStrings.passwordsDontMatch,
      );
      expect(Validators.confirmPassword('new123', 'new123'), isNull);
      // Case-sensitive.
      expect(
        Validators.confirmPassword('NEW123', 'new123'),
        AppStrings.passwordsDontMatch,
      );
    });
  });

  group('AddressModel mapping', () {
    const user = UserModel(
      uid: 'u',
      fullName: 'Steve',
      phone: '+92300',
      addressLine: ' Address Line 1 ',
      city: 'Lahore',
      state: 'Punjab',
      zipCode: '54000',
      country: 'Pakistan',
    );

    test('fromUser: HOME from the sign-up address (trimmed)', () {
      final home = AddressModel.fromUser(user);
      expect(home.type, 'HOME');
      expect(home.addressLine, 'Address Line 1');
      expect(home.city, 'Lahore');
      expect(home.state, 'Punjab');
      expect(home.zipCode, '54000');
      expect(home.country, 'Pakistan');
      expect(home.id, '');
      expect(home.isEmpty, isFalse);
    });

    test('displayText: "line, city, state zip, country", empties skipped', () {
      expect(
        AddressModel.fromUser(user).displayText,
        'Address Line 1, Lahore, Punjab 54000, Pakistan',
      );
      expect(
        const AddressModel(
          type: 'WORK',
          addressLine: 'Office 5',
          city: 'Karachi',
          zipCode: '74000',
        ).displayText,
        'Office 5, Karachi, 74000',
      );
      expect(
        const AddressModel(type: 'X', addressLine: 'A', city: '').displayText,
        'A',
      );
    });

    test('type stored uppercase', () {
      expect(AddressModel.normalizeType('  work '), 'WORK');
      const typed = AddressModel(type: 'office', addressLine: 'A', city: 'B');
      expect(typed.toFields()['type'], 'OFFICE');
      expect(AddressModel.fromMap(const {'type': 'home'}).type, 'HOME');
    });

    test('toMap: fields + server createdAt; toFields has no createdAt', () {
      const a = AddressModel(
        type: 'Work',
        addressLine: ' Office 5 ',
        city: 'Karachi',
        state: 'Sindh',
        zipCode: '74000',
        country: 'Pakistan',
      );
      final map = a.toMap();
      expect(map.keys.toSet(), {
        'type',
        'addressLine',
        'city',
        'state',
        'zipCode',
        'country',
        'createdAt',
      });
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['addressLine'], 'Office 5');
      expect(a.toFields().containsKey('createdAt'), isFalse);
    });

    test('fromMap round trip with id and Timestamp', () {
      final created = DateTime(2026, 11, 27, 10);
      final map = {
        ...const AddressModel(
          type: 'WORK',
          addressLine: 'Office 5',
          city: 'Karachi',
        ).toFields(),
        'createdAt': Timestamp.fromDate(created),
      };
      final back = AddressModel.fromMap(map, id: 'abc');
      expect(back.id, 'abc');
      expect(back.type, 'WORK');
      expect(back.createdAt, created);
      // Missing fields are safe.
      final sparse = AddressModel.fromMap(const {});
      expect(sparse.addressLine, '');
      expect(sparse.isEmpty, isTrue);
    });
  });

  group('Default payment method', () {
    test('parseMethod: enum name only', () {
      expect(PaymentController.parseMethod('paypal'), PaymentMethod.paypal);
      expect(
        PaymentController.parseMethod('googlePay'),
        PaymentMethod.googlePay,
      );
      expect(PaymentController.parseMethod(''), isNull);
      expect(PaymentController.parseMethod('visa'), isNull);
    });

    test('preselectDefault: only when nothing is selected', () {
      final c = Get.put(PaymentController());
      c.preselectDefault('applePay');
      expect(c.selected.value, PaymentMethod.applePay);
      expect(c.defaultMethod.value, PaymentMethod.applePay);

      c.select(PaymentMethod.paypal);
      c.preselectDefault('applePay');
      expect(c.selected.value, PaymentMethod.paypal); // user's choice kept
    });

    test('the in-session default wins over the stored one', () {
      final c = Get.put(PaymentController());
      c.defaultMethod.value = PaymentMethod.googlePay;
      c.preselectDefault('paypal');
      expect(c.selected.value, PaymentMethod.googlePay);
    });

    test('card is preselected only while a card is saved', () {
      final c = Get.put(PaymentController());
      c.preselectDefault('card');
      expect(c.selected.value, isNull);
      c.savedCard.value = const SavedCard(
        holderName: 'A',
        last4: '1234',
        expiry: '12/2099',
      );
      c.preselectDefault('card');
      expect(c.selected.value, PaymentMethod.card);
    });

    test('UserModel defaultPaymentMethod round trip', () {
      final back = UserModel.fromMap(
        FakeAuthService.user.copyWith(defaultPaymentMethod: 'paypal').toMap(),
      );
      expect(back.defaultPaymentMethod, 'paypal');
      expect(UserModel.fromMap(const {}).defaultPaymentMethod, '');
    });
  });
}
