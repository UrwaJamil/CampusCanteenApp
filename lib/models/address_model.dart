import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_strings.dart';
import 'user_model.dart';

/// A saved delivery address: Firestore `users/{uid}/addresses/{id}`
/// (auto id). [type] is stored uppercase ("HOME", "WORK").
class AddressModel {
  const AddressModel({
    this.id = '',
    required this.type,
    required this.addressLine,
    required this.city,
    this.state = '',
    this.zipCode = '',
    this.country = '',
    this.createdAt,
  });

  /// Firestore doc id ('' before the first save).
  final String id;
  final String type;
  final String addressLine;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  /// Server time of creation (list order). Null while pending.
  final DateTime? createdAt;

  /// Uppercased, trimmed type ("work " → "WORK").
  static String normalizeType(String type) => type.trim().toUpperCase();

  /// The HOME address created from the sign-up profile.
  factory AddressModel.fromUser(UserModel user) => AddressModel(
    type: AppStrings.homeAddressType,
    addressLine: user.addressLine.trim(),
    city: user.city.trim(),
    state: user.state.trim(),
    zipCode: user.zipCode.trim(),
    country: user.country.trim(),
  );

  /// Card text: "addressLine, city, state zipCode, country" (empty parts
  /// skipped; state and zip share one part).
  String get displayText {
    final stateZip = [
      state.trim(),
      zipCode.trim(),
    ].where((p) => p.isNotEmpty).join(' ');
    return [
      addressLine.trim(),
      city.trim(),
      stateZip,
      country.trim(),
    ].where((p) => p.isNotEmpty).join(', ');
  }

  /// True when there is nothing worth saving (no line and no city).
  bool get isEmpty => addressLine.trim().isEmpty && city.trim().isEmpty;

  AddressModel copyWith({String? id}) => AddressModel(
    id: id ?? this.id,
    type: type,
    addressLine: addressLine,
    city: city,
    state: state,
    zipCode: zipCode,
    country: country,
    createdAt: createdAt,
  );

  /// Editable fields only (used for create and update).
  Map<String, dynamic> toFields() => {
    'type': normalizeType(type),
    'addressLine': addressLine.trim(),
    'city': city.trim(),
    'state': state.trim(),
    'zipCode': zipCode.trim(),
    'country': country.trim(),
  };

  /// Firestore map for a new doc (createdAt = server time).
  Map<String, dynamic> toMap() => {
    ...toFields(),
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory AddressModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final created = map['createdAt'];
    return AddressModel(
      id: id,
      type: normalizeType(map['type'] as String? ?? ''),
      addressLine: map['addressLine'] as String? ?? '',
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      zipCode: map['zipCode'] as String? ?? '',
      country: map['country'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
