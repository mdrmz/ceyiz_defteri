import '../models/app_user.dart';

/// Signs the person in with their Google account. The UI depends only on
/// this interface; the Firebase implementation is in `data/firebase`.
abstract interface class AuthRepository {
  /// Emits the current user at once, then on every change.
  Stream<AppUser?> watchUser();

  AppUser? get currentUser;

  /// Returns the user, or null when the person closed the account picker.
  Future<AppUser?> signInWithGoogle();

  Future<void> signOut();
}

/// Used when Firebase is not set up in this build: nobody can sign in.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  @override
  Stream<AppUser?> watchUser() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}
}
