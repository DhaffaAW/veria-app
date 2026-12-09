// TODO: Replace with actual Firebase project config
// Run: flutterfire configure
// to generate this file automatically
// Then add your google-services.json (Android) and GoogleService-Info.plist (iOS)

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'AIzaSyD9Sok01xLrbX2RpFPdIwFfIxtzI-IsNos',
      appId: '1:879053873581:android:6e511f5c56e3942a834124',
      messagingSenderId: '879053873581',
      projectId: 'veria-app-6d7b7',
      authDomain: 'veria-app-6d7b7.firebaseapp.com',
      storageBucket: 'veria-app-6d7b7.firebasestorage.app',
    );
  }
}
