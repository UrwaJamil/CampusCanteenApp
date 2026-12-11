import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import 'auth_service.dart';

/// Firestore `users/{uid}`: live profile + profile edits + photo.
/// Rules (published): readable / writable only by that user.
class ProfileService {
  // Getter (not a field) so creating the service never touches Firebase.
  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection(AuthService.usersCollection);

  /// Live profile; emits null if the document doesn't exist.
  Stream<UserModel?> watchUser(String uid) =>
      _users.doc(uid).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : UserModel.fromMap(data, uid: doc.id);
      });

  /// Updates the editable profile fields only (never phone / uid /
  /// createdAt / photo).
  Future<void> updateProfile(
    String uid, {
    required String fullName,
    required String email,
    required String addressLine,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) => _guard(
    () => _users.doc(uid).update({
      'fullName': fullName,
      'email': email,
      'addressLine': addressLine,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    }),
  );

  /// Admin Edit Profile "Update": businessName, email, address and the
  /// store photo ('' removes it) in ONE update (never phone / role /
  /// adminCode). Starts at once; the Future is the server acknowledgement
  /// (the UI must not await it: `FirestoreWrites.fireAndReport`).
  Future<void> updateAdminProfile(
    String uid, {
    required String businessName,
    required String email,
    required String address,
    required String photoBase64,
  }) => _guard(
    () => _users.doc(uid).update({
      'businessName': businessName,
      'email': email,
      'address': address,
      'photoBase64': photoBase64.isEmpty ? FieldValue.delete() : photoBase64,
    }),
  );

  /// Saves the base64 photo; null / '' removes it.
  Future<void> updatePhoto(String uid, String? photoBase64) => _guard(
    () => _users.doc(uid).update({
      'photoBase64': (photoBase64 == null || photoBase64.isEmpty)
          ? FieldValue.delete()
          : photoBase64,
    }),
  );

  /// Settings → Payment Method: users/{uid}.defaultPaymentMethod = enum
  /// NAME only ("card", "paypal", ...). Never card data.
  Future<void> updateDefaultPaymentMethod(String uid, String methodName) =>
      _guard(
        () => _users.doc(uid).update({'defaultPaymentMethod': methodName}),
      );

  /// Delete Account: every doc in users/{uid}/orders and
  /// users/{uid}/addresses (batches of [_deleteBatch]), then users/{uid}.
  /// Must run BEFORE the Auth user is deleted (rules need the user).
  Future<void> deleteAllUserData(String uid) => _guard(() async {
    final user = _users.doc(uid);
    for (final sub in deletableSubcollections) {
      while (true) {
        final page = await user.collection(sub).limit(_deleteBatch).get();
        if (page.docs.isEmpty) break;
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }
    await user.delete();
  });

  /// Subcollections removed by [deleteAllUserData].
  static const List<String> deletableSubcollections = ['orders', 'addresses'];
  static const int _deleteBatch = 400; // Firestore batch limit is 500

  static Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } on FirebaseException catch (e) {
      throw AuthFailure(AuthService.messageFor(e.code));
    }
  }
}
