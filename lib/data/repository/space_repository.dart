import '../models/space_sharing.dart';

/// An item created for a new space.
typedef ItemSeed = ({String name, int quantity});

/// A category created for a new space, with the items it starts with.
typedef CategorySeed = ({String name, String icon, List<ItemSeed> items});

/// Manages spaces. Every device has a home space, created on first launch.
/// A space joined with an invite code is kept next to it, and the selected
/// space is the one the screens show.
abstract interface class SpaceRepository {
  /// Owner of a space that has not been shared yet.
  static const localOwnerId = 'local';

  /// Returns the id of the home space, creating it with [seeds] as its
  /// categories and starter items on first launch.
  Future<String> ensureLocalSpace({
    required String name,
    required List<CategorySeed> seeds,
  });

  /// The space chosen with [selectSpace], or null when none is chosen or it
  /// was left. Emits again when it changes.
  Stream<String?> watchSelectedSpaceId();

  /// Shows [spaceId] on every screen; null goes back to the home space.
  Future<void> selectSpace(String? spaceId);

  /// Sharing state and members of [spaceId].
  Stream<SpaceSharing> watchSharing(String spaceId);
}
