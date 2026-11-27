import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  /// Creates the auth user, then writes `users/{uid}`. If the Firestore
  /// write fails the auth user is deleted so the phone can be reused.
  Future<UserModel> signUp(UserModel user, String password) async {
    final UserCredential cred;
    try {
      cred = await _auth.createUserWithEmailAndPassword(
        email: phoneToEmail(user.phone),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code));
    }

    final saved = user.copyWith(
      uid: cred.user!.uid,
      phone: normalizePhone(user.phone),
    );
    try {
      await _users.doc(saved.uid).set(saved.toMap());
      return saved;
    } on FirebaseException catch (e) {
      await cred.user?.delete();
      throw AuthFailure(messageFor(e.code));
    }
  }

  Future<User> signIn(String phone, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: phoneToEmail(phone),
        password: password,
      );
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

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
