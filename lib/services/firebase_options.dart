import 'package:firebase_core/firebase_core.dart';

/// Firebase options untuk different platforms
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  /// Android Firebase options
  /// TODO: Replace dengan actual firebase project credentials dari google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC_67AS-ewtlYFEEo3gX33oP6_JHyAKmvk',
    appId: '1:735101162067:android:3a50e722a50ecfcee5eca6',
    messagingSenderId: '735101162067',
    projectId: 'mobile-skripsi',
    storageBucket: 'mobile-skripsi.firebasestorage.app',
  );

  /// iOS Firebase options
  /// TODO: Replace dengan actual firebase project credentials dari GoogleService-Info.plist
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.mobileSkripsi',
  );
}
