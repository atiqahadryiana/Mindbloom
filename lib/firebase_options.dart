import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet. Run `flutterfire configure` and replace '
      'lib/firebase_options.dart` with the generated file.',
    );
  }

  static bool get isConfigured => !kDebugMode ? false : false;
}
