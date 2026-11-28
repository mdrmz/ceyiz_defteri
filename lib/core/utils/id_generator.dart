import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Ids are generated on the device so records can be created offline and
/// later synced to Firestore without collisions.
String newId() => _uuid.v4();
