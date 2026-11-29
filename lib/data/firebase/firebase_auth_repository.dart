import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_user.dart';
import '../repository/auth_repository.dart';

/// [AuthRepository] that signs in to Firebase with a Google account.
///
/// The Google client id comes from `google-services.json`, so nothing is
/// configured in code.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._google);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleReady;

  static AppUser? _toUser(User? user) => user == null
      ? null
      : AppUser(id: user.uid, displayName: user.displayName, email: user.email);

  @override
  Stream<AppUser?> watchUser() => _auth.userChanges().map(_toUser);

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Future<AppUser?> signInWithGoogle() async {
    await (_googleReady ??= _google.initialize());
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      rethrow;
    }
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    return _toUser(result.user);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleReady != null) await _google.signOut();
  }
}
