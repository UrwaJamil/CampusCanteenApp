import 'package:cloud_firestore/cloud_firestore.dart';

/// A customer profile stored at Firestore `users/{uid}`.
class UserModel {
  const UserModel({
    this.uid = '',
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    this.email = '',
    this.photoBase64 = '',
    this.defaultPaymentMethod = '',
    this.role = roleUser,
    this.businessName = '',
    this.address = '',
    this.createdAt,
  });

  /// `users/{uid}.role` values. Accounts created before roles existed have
  /// no role field and are read as [roleUser].
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  /// Firebase Auth uid (also the document id). Empty until sign-up succeeds.
  final String uid;
  final String fullName;

  /// Normalised phone, e.g. "+923001234567". The login ID: never edited.
  final String phone;
  final String addressLine;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  /// Optional contact email (NOT the hidden login pseudo email).
  final String email;

  /// Profile photo as base64 JPEG (max 500 KB encoded), '' = no photo.
  /// Stored in the user doc because Firebase Storage needs a paid plan.
  final String photoBase64;

  /// PaymentMethod enum NAME chosen in Settings ("card", "paypal", ...),
  /// '' = none. Never card data.
  final String defaultPaymentMethod;

  /// [roleUser] or [roleAdmin]. Written once at sign-up; the security rules
  /// never let the user change it. The admin access code is NOT part of
  /// this model: it is never read back, shown or logged.
  final String role;

  bool get isAdmin => role == roleAdmin;

  /// Admin Profile (Figma "Supplier profile"): the store / business name
  /// and a one-line address (admins have no addressLine / city / ...).
  /// '' when not set. Written only by the admin Edit Profile and the seed.
  final String businessName;
  final String address;

  /// Server time of sign-up. Null before the document is written.
  final DateTime? createdAt;

  bool get hasPhoto => photoBase64.isNotEmpty;

  UserModel copyWith({
    String? uid,
    String? fullName,
    String? phone,
    String? addressLine,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? email,
    String? photoBase64,
    String? defaultPaymentMethod,
    String? role,
    String? businessName,
    String? address,
  }) => UserModel(
    uid: uid ?? this.uid,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    addressLine: addressLine ?? this.addressLine,
    city: city ?? this.city,
    state: state ?? this.state,
    zipCode: zipCode ?? this.zipCode,
    country: country ?? this.country,
    email: email ?? this.email,
    photoBase64: photoBase64 ?? this.photoBase64,
    defaultPaymentMethod: defaultPaymentMethod ?? this.defaultPaymentMethod,
    role: role ?? this.role,
    businessName: businessName ?? this.businessName,
    address: address ?? this.address,
    createdAt: createdAt,
  );

  /// Firestore map. `createdAt` falls back to the server timestamp.
  Map<String, dynamic> toMap() => {
    'uid': uid,
    'fullName': fullName,
    'phone': phone,
    'addressLine': addressLine,
    'city': city,
    'state': state,
    'zipCode': zipCode,
    'country': country,
    'email': email,
    'photoBase64': photoBase64,
    'defaultPaymentMethod': defaultPaymentMethod,
    'role': role,
    if (businessName.isNotEmpty) 'businessName': businessName,
    if (address.isNotEmpty) 'address': address,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory UserModel.fromMap(Map<String, dynamic> map, {String? uid}) {
    final created = map['createdAt'];
    return UserModel(
      uid: uid ?? map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      addressLine: map['addressLine'] as String? ?? '',
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      zipCode: map['zipCode'] as String? ?? '',
      country: map['country'] as String? ?? '',
      email: map['email'] as String? ?? '',
      photoBase64: map['photoBase64'] as String? ?? '',
      defaultPaymentMethod: map['defaultPaymentMethod'] as String? ?? '',
      // Missing (old accounts) or unknown → user.
      role: map['role'] == roleAdmin ? roleAdmin : roleUser,
      businessName: map['businessName'] as String? ?? '',
      address: map['address'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
