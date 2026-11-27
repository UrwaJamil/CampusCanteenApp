import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/input_formatters.dart';
import 'package:smart_canteen/utils/validators.dart';

/// Runs [formatter] as if [typed] replaced the whole field.
String _format(TextInputFormatter formatter, String typed) => formatter
    .formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: typed,
        selection: TextSelection.collapsed(offset: typed.length),
      ),
    )
    .text;

// Test-only numbers (not real cards).
const _number = '4000123412345678';
const _cvv = '321';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  group('Card formatters', () {
    test('card number: digits only, max 16, space every 4', () {
      const f = CardNumberInputFormatter();
      expect(_format(f, '1253'), '1253');
      expect(_format(f, '12534'), '1253 4');
      expect(_format(f, _number), '4000 1234 1234 5678');
      expect(_format(f, '4000-1234 abcd 1234'), '4000 1234 1234');
      expect(_format(f, '${_number}999'), '4000 1234 1234 5678');
      final value = f.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '12345'),
      );
      expect(value.selection.baseOffset, value.text.length);
    });

    test('expiry: digits only, "/" after the month, max MM/YYYY', () {
      const f = ExpiryDateInputFormatter();
      expect(_format(f, '1'), '1');
      expect(_format(f, '12'), '12');
      expect(_format(f, '122'), '12/2');
      expect(_format(f, '122030'), '12/2030');
      expect(_format(f, '12/2030'), '12/2030');
      expect(_format(f, '1220301'), '12/2030');
      expect(_format(f, 'ab0a5'), '05');
    });

    test('cvv: digits only, max 4', () {
      // Run the formatters in order, like the TextField does.
      String cvv(String typed) => CvvInputFormatters.all
          .fold(
            TextEditingValue(text: typed),
            (value, f) => f.formatEditUpdate(TextEditingValue.empty, value),
          )
          .text;
      expect(cvv('12a3'), '123');
      expect(cvv('12345'), '1234');
    });
  });

  group('Card validators', () {
    test('holder name required', () {
      expect(Validators.cardHolder(''), isNotNull);
      expect(Validators.cardHolder('   '), isNotNull);
      expect(Validators.cardHolder('Steve Harvey'), isNull);
    });

    test('card number: exactly 16 digits (spaces ignored)', () {
      expect(
        Validators.cardNumber(''),
        AppStrings.fieldRequired(AppStrings.cardNumber),
      );
      expect(Validators.cardNumber('4000 1234 1234 567'), isNotNull);
      expect(Validators.cardNumber('4000 1234 1234 5678'), isNull);
      expect(Validators.cardNumber(_number), isNull);
      expect(Validators.cardNumber('4000 1234 1234 567x'), isNotNull);
    });

    test('expiry: MM/YYYY, month 01-12, not in the past', () {
      final now = DateTime(2026, 11, 26);
      String? v(String s) => Validators.expiry(s, now: now);
      expect(v(''), AppStrings.fieldRequired(AppStrings.expireDate));
      expect(v('1/2027'), AppStrings.invalidExpiry);
      expect(v('12/27'), AppStrings.invalidExpiry);
      expect(v('00/2027'), AppStrings.invalidExpiryMonth);
      expect(v('13/2027'), AppStrings.invalidExpiryMonth);
      expect(v('10/2026'), AppStrings.cardExpired); // last month
      expect(v('01/2025'), AppStrings.cardExpired);
      expect(v('11/2026'), isNull); // this month is still valid
      expect(v('12/2026'), isNull);
      expect(v('01/2030'), isNull);
    });

    test('cvv: 3 or 4 digits', () {
      expect(Validators.cvv(''), AppStrings.fieldRequired(AppStrings.cvv));
      expect(Validators.cvv('12'), AppStrings.invalidCvv);
      expect(Validators.cvv('12345'), AppStrings.invalidCvv);
      expect(Validators.cvv('12a'), AppStrings.invalidCvv);
      expect(Validators.cvv('123'), isNull);
      expect(Validators.cvv('1234'), isNull);
    });
  });

  group('PaymentController security', () {
    PaymentController fill(PaymentController c) {
      c.holderController.text = ' Steve Harvey ';
      c.numberController.text = '4000 1234 1234 5678';
      c.expiryController.text = '12/2099';
      c.cvvController.text = _cvv;
      return c;
    }

    test('saveCard keeps only holder, last 4 and expiry, wipes the form', () {
      final c = fill(Get.put(PaymentController()));
      expect(c.saveCard(), isTrue);

      final card = c.savedCard.value!;
      expect(card.holderName, 'Steve Harvey');
      expect(card.last4, '5678');
      expect(card.expiry, '12/2099');
      expect(c.selected.value, PaymentMethod.card);

      // The full number and CVV are gone from every field.
      expect(c.numberController.text, isEmpty);
      expect(c.cvvController.text, isEmpty);
      expect(c.holderController.text, isEmpty);
      expect(c.expiryController.text, isEmpty);

      // Nothing printable contains the number or the CVV.
      final printed = '$card ${card.holderName} ${card.last4} ${card.expiry}';
      expect(printed, isNot(contains('4000')));
      expect(printed, isNot(contains('1234')));
      expect(printed, isNot(contains(_cvv)));
      expect(card.toString(), 'SavedCard(**** 5678)');
    });

    test('invalid form saves nothing and keeps the user input', () {
      final c = fill(Get.put(PaymentController()));
      c.cvvController.text = '1';
      expect(c.saveCard(), isFalse);
      expect(c.savedCard.value, isNull);
      expect(c.selected.value, isNull);
      expect(c.numberController.text, isNotEmpty); // user can fix the CVV
    });

    test('clearCardForm wipes everything and renews the form key', () {
      final c = fill(Get.put(PaymentController()));
      final oldKey = c.formKey;
      c.clearCardForm();
      expect(c.numberController.text, isEmpty);
      expect(c.cvvController.text, isEmpty);
      expect(c.formKey, isNot(same(oldKey)));
    });

    test('selection helpers', () {
      final c = Get.put(PaymentController());
      expect(c.selected.value, isNull);
      c.select(PaymentMethod.googlePay);
      expect(c.isSelected(PaymentMethod.googlePay), isTrue);
      expect(c.isSelected(PaymentMethod.paypal), isFalse);
      c.resetSelection();
      expect(c.selected.value, isNull);
    });
  });
}
