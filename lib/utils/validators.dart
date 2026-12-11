import 'package:flutter/widgets.dart';

import 'app_strings.dart';

/// Form field validators. Each returns null when valid, else an error text.
class Validators {
  Validators._();

  static const int minPasswordLength = 6;

  /// Pakistani mobile: 03XXXXXXXXX or +923XXXXXXXXX (also 923XXXXXXXXX).
  /// Spaces and dashes are ignored, so "+923000 0000000"-style input works.
  static final RegExp _pkPhone = RegExp(r'^(03\d{9}|\+?923\d{9})$');

  /// Non-empty (after trimming).
  static FormFieldValidator<String> required(String fieldName) =>
      (value) => (value == null || value.trim().isEmpty)
      ? AppStrings.fieldRequired(fieldName)
      : null;

  static String? phone(String? value) {
    final v = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (v.isEmpty) return AppStrings.fieldRequired(AppStrings.phoneLabel);
    return _pkPhone.hasMatch(v) ? null : AppStrings.invalidPhone;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return AppStrings.fieldRequired(AppStrings.passwordLabel);
    return v.length < minPasswordLength ? AppStrings.passwordTooShort : null;
  }

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Optional email: empty is fine, otherwise a basic "a@b.co" format.
  static String? optionalEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    return _email.hasMatch(v) ? null : AppStrings.invalidEmail;
  }

  // ───────── Password Manager ─────────

  /// Current password: required only (Firebase checks it).
  static String? currentPassword(String? value) => (value ?? '').isEmpty
      ? AppStrings.fieldRequired(AppStrings.currentPassword)
      : null;

  /// New password: required, min 6, different from [current].
  static String? newPassword(String? value, String current) {
    final v = value ?? '';
    if (v.isEmpty) return AppStrings.fieldRequired(AppStrings.newPassword);
    if (v.length < minPasswordLength) return AppStrings.passwordTooShort;
    if (v == current) return AppStrings.newPasswordSameAsCurrent;
    return null;
  }

  /// Confirm: required, equal to [newPassword].
  static String? confirmPassword(String? value, String newPassword) {
    final v = value ?? '';
    if (v.isEmpty) {
      return AppStrings.fieldRequired(AppStrings.confirmNewPassword);
    }
    return v == newPassword ? null : AppStrings.passwordsDontMatch;
  }

  // ───────── Add Card (demo only; values are never stored) ─────────

  static const int cardNumberLength = 16;

  static String? cardHolder(String? value) =>
      required(AppStrings.cardHolderName)(value);

  /// Exactly 16 digits (spaces from the formatter are ignored).
  static String? cardNumber(String? value) {
    final digits = (value ?? '').replaceAll(' ', '');
    if (digits.isEmpty) return AppStrings.fieldRequired(AppStrings.cardNumber);
    return RegExp(r'^\d{16}$').hasMatch(digits)
        ? null
        : AppStrings.invalidCardNumber;
  }

  /// "MM/YYYY", month 01–12, not before the current month. [now] is for
  /// tests.
  static String? expiry(String? value, {DateTime? now}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return AppStrings.fieldRequired(AppStrings.expireDate);
    final match = RegExp(r'^(\d{2})/(\d{4})$').firstMatch(v);
    if (match == null) return AppStrings.invalidExpiry;
    final month = int.parse(match.group(1)!);
    final year = int.parse(match.group(2)!);
    if (month < 1 || month > 12) return AppStrings.invalidExpiryMonth;
    final today = now ?? DateTime.now();
    final expired =
        year < today.year || (year == today.year && month < today.month);
    return expired ? AppStrings.cardExpired : null;
  }

  /// 3 or 4 digits.
  static String? cvv(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return AppStrings.fieldRequired(AppStrings.cvv);
    return RegExp(r'^\d{3,4}$').hasMatch(v) ? null : AppStrings.invalidCvv;
  }

  // ───────── Admin menu ─────────

  /// Category name: not empty and not already used by another category
  /// (case-insensitive, trimmed). [existing] = the current names; when
  /// renaming, pass [currentName] so keeping (or re-casing) it is allowed.
  static String? categoryName(
    String? value,
    Iterable<String> existing, {
    String? currentName,
  }) {
    final name = (value ?? '').trim().toLowerCase();
    if (name.isEmpty) return AppStrings.fieldRequired(AppStrings.categoryName);
    final keep = currentName?.trim().toLowerCase();
    final taken = existing.any(
      (e) => e.trim().toLowerCase() == name && e.trim().toLowerCase() != keep,
    );
    return taken ? AppStrings.categoryExists : null;
  }

  /// Set Price: required, digits, more than 0.
  static String? menuPrice(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return AppStrings.fieldRequired(AppStrings.setPrice);
    final price = int.tryParse(text);
    return (price == null || price <= 0)
        ? AppStrings.priceMustBePositive
        : null;
  }

  /// Discount: optional (empty = 0); if given it must be less than the
  /// price (an invalid price is reported by [menuPrice] instead).
  static String? menuDiscount(String? value, String priceText) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final discount = int.tryParse(text);
    final price = int.tryParse(priceText.trim());
    if (discount == null) return AppStrings.discountTooHigh;
    if (price == null || price <= 0) return null;
    return discount >= price ? AppStrings.discountTooHigh : null;
  }
}
