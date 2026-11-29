/// The signed-in person, from their Google account.
class AppUser {
  const AppUser({required this.id, this.displayName, this.email});

  final String id;
  final String? displayName;
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.displayName == displayName &&
      other.email == email;

  @override
  int get hashCode => Object.hash(id, displayName, email);
}
