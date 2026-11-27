import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// A named app keeps local emulators independent of Android's auto-created app.
class AppFirebase {
  static const emulated = bool.fromEnvironment('USE_FIREBASE_EMULATORS');
  static FirebaseApp get app =>
      Firebase.app(emulated ? 'rental-demo' : '[DEFAULT]');
  static FirebaseAuth get auth => FirebaseAuth.instanceFor(app: app);
  static FirebaseFirestore get firestore =>
      FirebaseFirestore.instanceFor(app: app);
  static Future<void> initialize() async {
    if (!emulated) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return;
    }
    await Firebase.initializeApp(
      name: 'rental-demo',
      options: FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: kIsWeb
            ? '1:1234567890:web:1234567890abcdef'
            : '1:1234567890:android:1234567890abcdef',
        messagingSenderId: '1234567890',
        projectId: 'demo-rental-acceptance',
        authDomain: 'demo-rental-acceptance.firebaseapp.com',
      ),
    );
    const host = String.fromEnvironment(
      'FIREBASE_EMULATOR_HOST',
      defaultValue: 'localhost',
    );
    await auth.useAuthEmulator(host, 9099);
    firestore.settings = const Settings(persistenceEnabled: false);
    firestore.useFirestoreEmulator(host, 8080);
  }
}
