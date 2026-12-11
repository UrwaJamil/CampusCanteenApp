import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show protected;

import '../models/user_model.dart';
import '../utils/app_strings.dart';

/// Error with a user-friendly [message], thrown by [AuthService].
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Firebase needs a fresh sign-in before deleting the account: ask for the
/// password, [AuthService.reauthenticate], then retry.
class RecentLoginRequired implements Exception {
  const RecentLoginRequired();
}

/// Firebase Auth + Firestore `users` collection.
///
/// Login is Phone Number + Password. Firebase has no phone+password auth, so
/// the phone is turned into a hidden pseudo email: `<digits>@smartcanteen.app`
/// (e.g. 03001234567 / +923001234567 → 923001234567@smartcanteen.app).
class AuthService {
  static const String pseudoEmailDomain = 'smartcanteen.app';
  static const String usersCollection = 'users';

  // Getters (not fields) so creating the service never touches Firebase.
  FirebaseAuth get _auth => FirebaseAuth.instance;
  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection(usersCollection);

  User? get currentUser => _auth.currentUser;

  /// uid of the signed-in user, or null. Controllers use this (not
  /// [currentUser]) so tests can override it without a Firebase User.
  String? get currentUid => currentUser?.uid;

  /// Digits in international Pakistani form: "03001234567" → "923001234567".
  static String phoneDigits(String phone) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = '92${digits.substring(1)}';
    } else if (digits.length == 10 && digits.startsWith('3')) {
      digits = '92$digits';
    }
    return digits;
  }

  /// "+923001234567": the format stored in Firestore.
  static String normalizePhone(String phone) => '+${phoneDigits(phone)}';

  static String phoneToEmail(String phone) =>
      '${phoneDigits(phone)}@$pseudoEmailDomain';

  /// `users/{uid}` field the security rules compare with the secret admin
  /// code. The code itself exists ONLY in the Firestore rules: the admin
  /// types it on Sign Up. It is written once and never read back or shown.
  static const String adminCodeField = 'adminCode';

  // ───────── Role (cached for the route middlewares) ─────────

  String? _role;

  /// Role of the signed-in user once known ([loadRole], [signUp]), else
  /// null. Read synchronously by the route middlewares.
  String? get currentRole => _role;

  bool get isAdmin => _role == UserModel.roleAdmin;

  /// Forgets the cached role (sign out).
  @protected
  void clearRole() => _role = null;

  /// Reads `users/{uid}.role` and caches it. A missing doc or field (old
  /// accounts) means [UserModel.roleUser]. Throws [AuthFailure] if the
  /// read fails.
  Future<String> loadRole(String uid) async {
    final user = await getUserData(uid);
    return _role = user?.role ?? UserModel.roleUser;
  }

  // ───────── Sign up / in / out ─────────

  /// Creates the Auth user, then writes `users/{uid}`: role 'user', or
  /// role 'admin' + [adminCode] when [adminCode] is given (the rules only
  /// accept it if the code is right).
  ///
  /// If the Firestore write fails, the just-created Auth user is deleted,
  /// so no half-created account remains: permission-denied for an admin
  /// sign-up → [AppStrings.invalidAdminCode], anything else → the friendly
  /// [messageFor] text.
  Future<UserModel> signUp(
    UserModel user,
    String password, {
    String? adminCode,
  }) async {
    final isAdmin = adminCode != null;
    final uid = await createAuthUser(phoneToEmail(user.phone), password);

    final saved = user.copyWith(
      uid: uid,
      phone: normalizePhone(user.phone),
      role: isAdmin ? UserModel.roleAdmin : UserModel.roleUser,
    );
    try {
      await writeUserDoc(uid, {
        ...saved.toMap(),
        if (isAdmin) adminCodeField: adminCode,
      });
    } catch (e) {
      await _discardCreatedUser();
      final code = e is FirebaseException ? e.code : '';
      throw AuthFailure(
        isAdmin && code == 'permission-denied'
            ? AppStrings.invalidAdminCode
            : messageFor(code),
      );
    }
    _role = saved.role;
    return saved;
  }

  /// Deletes the Auth user created by a failed [signUp]. If even that
  /// fails, at least sign out so the app never stays signed in to an
  /// account without a profile.
  Future<void> _discardCreatedUser() async {
    try {
      await deleteCreatedUser();
    } catch (_) {
      try {
        await signOut();
      } catch (_) {}
    }
  }

  /// Firebase step of [signUp]: creates the Auth user, returns its uid.
  /// Overridden by test fakes.
  @protected
  Future<String> createAuthUser(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return cred.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code));
    }
  }

  /// Firebase step of [signUp]: creates `users/{uid}`. Throws the raw
  /// [FirebaseException] (e.g. permission-denied). Overridden by fakes.
  @protected
  Future<void> writeUserDoc(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).set(data);

  /// Firebase step of [signUp]: deletes the just-created Auth user.
  /// Overridden by fakes.
  @protected
  Future<void> deleteCreatedUser() async => currentUser?.delete();

  /// Signs in and returns the uid. Callers then [loadRole] to route.
  Future<String> signIn(String phone, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: phoneToEmail(phone),
        password: password,
      );
      return cred.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code));
    }
  }

  Future<void> signOut() {
    clearRole();
    return _auth.signOut();
  }

  // ───────── Account (Settings) ─────────

  /// Firebase only deletes an account / changes a password if the user
  /// signed in recently (about 5 minutes).
  static const Duration recentLoginWindow = Duration(minutes: 5);

  /// True when the last sign-in is too old for sensitive operations, so the
  /// UI asks for the password BEFORE deleting anything.
  bool get needsRecentLogin {
    final last = currentUser?.metadata.lastSignInTime;
    if (last == null) return true;
    return DateTime.now().difference(last) > recentLoginWindow;
  }

  /// Re-signs in with the hidden pseudo email (the Auth user's email) and
  /// [password]. Wrong password → [AppStrings.incorrectPassword].
  Future<void> reauthenticate(String password) async {
    final user = currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure(AppStrings.genericError);
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
        _isWrongPassword(e.code)
            ? AppStrings.incorrectPassword
            : messageFor(e.code),
      );
    }
  }

  /// Reauthenticates with [currentPassword], then sets [newPassword].
  /// Wrong current password → [AppStrings.currentPasswordIncorrect].
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure(AppStrings.genericError);
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
        _isWrongPassword(e.code)
            ? AppStrings.currentPasswordIncorrect
            : messageFor(e.code),
      );
    }
  }

  /// Deletes the Firebase Auth user (the Firestore data must be deleted
  /// FIRST, while the user can still pass the security rules).
  /// Throws [RecentLoginRequired] if Firebase wants a fresh sign-in.
  Future<void> deleteCurrentUser() async {
    final user = currentUser;
    if (user == null) throw const AuthFailure(AppStrings.genericError);
    try {
      await user.delete();
      clearRole();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') throw const RecentLoginRequired();
      throw AuthFailure(messageFor(e.code));
    }
  }

  static bool _isWrongPassword(String code) =>
      code == 'wrong-password' ||
      code == 'invalid-credential' ||
      code == 'user-mismatch' ||
      code == 'invalid-login-credentials';

  /// Profile from `users/{uid}`, or null if the document doesn't exist.
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      final data = doc.data();
      return data == null ? null : UserModel.fromMap(data, uid: doc.id);
    } on FirebaseException catch (e) {
      throw AuthFailure(messageFor(e.code));
    }
  }

  /// Firebase error code → user-friendly AppStrings text (shared by all
  /// services).
  static String messageFor(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AppStrings.phoneAlreadyRegistered;
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return AppStrings.incorrectCredentials;
      case 'weak-password':
        return AppStrings.weakPassword;
      case 'network-request-failed':
      case 'unavailable':
        return AppStrings.networkError;
      case 'too-many-requests':
        return AppStrings.tooManyRequests;
      default:
        return AppStrings.genericError;
    }
  }
}
