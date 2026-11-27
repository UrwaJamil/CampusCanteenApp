import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pubspec registers Sen (single variable asset) and Lato 400', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    Map<String, dynamic> family(String name) => manifest
        .cast<Map<String, dynamic>>()
        .firstWhere((f) => f['family'] == name);

    final sen = family('Sen')['fonts'] as List;
    expect(sen, hasLength(1));
    expect(sen.single['asset'], 'assets/fonts/Sen-Variable.ttf');

    final lato = family('Lato')['fonts'] as List;
    expect(lato, hasLength(1));
    expect(lato.single['asset'], 'assets/fonts/Lato-Regular.ttf');
    expect(lato.single['weight'], 400);
  });

  test('Sen styles set fontWeight and the matching wght variation', () {
    expect(AppTextStyles.sheetTotal.fontFamily, 'Sen');
    expect(AppTextStyles.sheetTotal.fontWeight, FontWeight.w400);
    expect(AppTextStyles.sheetTotal.fontVariations, const [
      FontVariation('wght', 400),
    ]);
    expect(AppTextStyles.addToCart.fontFamily, 'Sen');
    expect(AppTextStyles.addToCart.fontWeight, FontWeight.w700);
    expect(AppTextStyles.addToCart.fontVariations, const [
      FontVariation('wght', 700),
    ]);
  });

  test('Delivery address box text: Lato 400 12 / 1.4, spacing 0.12', () {
    const s = AppTextStyles.deliveryBoxText;
    expect(s.fontFamily, 'Lato');
    expect(s.fontWeight, FontWeight.w400);
    expect(s.fontSize, 12);
    expect(s.height, 1.4);
    expect(s.letterSpacing, 0.12);
    expect(s.color, AppColors.deliveryBoxText);
    expect(AppColors.deliveryBoxText, const Color(0xFF1D1D1D));
  });
}
