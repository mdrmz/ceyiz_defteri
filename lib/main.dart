import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repository/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bundled Fraunces and Manrope fonts are under the SIL Open Font License.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Fraunces', 'Manrope'], text);
  });
  runApp(
    ProviderScope(
      overrides: [cloudReadyProvider.overrideWithValue(await _startFirebase())],
      child: const CeyizApp(),
    ),
  );
}

/// Starts Firebase from `google-services.json`. Without that file (or
/// when it fails) the app still works, only sharing is off.
Future<bool> _startFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } on Object catch (e) {
    debugPrint('Firebase is not set up, sharing is off: $e');
    return false;
  }
}
