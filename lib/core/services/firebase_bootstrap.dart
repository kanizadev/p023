import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:p023/firebase_options.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static bool _authReady = false;

  static bool get isInitialized => _initialized;
  static bool get isAuthReady => _authReady;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
    } catch (e, stack) {
      debugPrint('Firebase init failed: $e\n$stack');
      return;
    }

    try {
      await FirebaseAuth.instance.signInAnonymously();
      _authReady = true;
    } catch (e, stack) {
      // Common when Anonymous sign-in is not enabled in Firebase Console.
      debugPrint('Firebase anonymous auth skipped: $e\n$stack');
      _authReady = false;
    }
  }
}
