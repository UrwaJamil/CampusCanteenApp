import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/address_model.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

/// Firestore `users/{uid}/addresses/{id}` (auto ids).
/// Rules (published): the user has full access to users/{uid} and all of
/// its subcollections.
class AddressService {
  static const String addressesCollection = 'addresses';

  /// users/{uid} flag: the sign-up HOME address was created once, so it is
  /// not re-created after the user deletes it.
  static const String seededField = 'addressesSeeded';

  // Getters (not fields) so creating the service never touches Firebase.
  DocumentReference<Map<String, dynamic>> _user(String uid) => FirebaseFirestore
      .instance
      .collection(AuthService.usersCollection)
      .doc(uid);
  CollectionReference<Map<String, dynamic>> _addresses(String uid) =>
      _user(uid).collection(addressesCollection);

  /// All addresses, oldest first.
  Stream<List<AddressModel>> watchAddresses(String uid) =>
      _addresses(uid)
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snap) => snap.docs
                .map((doc) => AddressModel.fromMap(doc.data(), id: doc.id))
                .toList(),
          );

  /// First open of Address: if the HOME address was never created and the
  /// user has no addresses, create "HOME" from the sign-up profile.
  /// Returns true if it created one.
  Future<bool> seedFromProfileIfNeeded(String uid, UserModel user) =>
      _guard(() async {
        final userDoc = await _user(uid).get();
        if (userDoc.data()?[seededField] == true) return false;
        final existing = await _addresses(uid).limit(1).get();
        final home = AddressModel.fromUser(user);
        final create = existing.docs.isEmpty && !home.isEmpty;
        if (create) await _addresses(uid).add(home.toMap());
        await _user(uid).set({seededField: true}, SetOptions(merge: true));
        return create;
      });

  Future<void> addAddress(String uid, AddressModel address) =>
      _guard(() => _addresses(uid).add(address.toMap()));

  /// Updates the editable fields (keeps createdAt / the list position).
  Future<void> updateAddress(String uid, AddressModel address) =>
      _guard(() => _addresses(uid).doc(address.id).update(address.toFields()));

  Future<void> deleteAddress(String uid, String id) =>
      _guard(() => _addresses(uid).doc(id).delete());

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw AuthFailure(AuthService.messageFor(e.code));
    }
  }
}
