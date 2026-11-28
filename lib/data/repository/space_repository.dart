/// A category created for a new space.
typedef CategorySeed = ({String name, String icon});

/// Manages spaces. Until sign-in arrives (M5) the app works in a single
/// local space owned by [SpaceRepository.localOwnerId].
abstract interface class SpaceRepository {
  static const localOwnerId = 'local';

  /// Returns the id of the local space, creating it with [seeds] as its
  /// categories on first launch.
  Future<String> ensureLocalSpace({
    required String name,
    required List<CategorySeed> seeds,
  });
}
