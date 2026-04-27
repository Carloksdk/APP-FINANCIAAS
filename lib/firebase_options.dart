import 'package:firebase_core/firebase_core.dart';

/// Replace these placeholder values by running:
/// `flutterfire configure --project=<your-firebase-project-id>`.
///
/// The app code is fully wired to Firebase Auth and Firestore. Real Firebase
/// apps require platform files (google-services.json / GoogleService-Info.plist)
/// and the generated options below before running on devices.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: 'REPLACE_ME',
        appId: 'REPLACE_ME',
        messagingSenderId: 'REPLACE_ME',
        projectId: 'REPLACE_ME',
        authDomain: 'REPLACE_ME.firebaseapp.com',
        storageBucket: 'REPLACE_ME.appspot.com',
      );
}
