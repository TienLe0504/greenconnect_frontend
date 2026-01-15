// File generated manually based on Firebase Console configuration
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDJHy3p3uN204HJ5yxI2-eSQwLbYi474Us',
    appId: '1:638386564394:web:adfe2613cd0c8812a9c253',
    messagingSenderId: '638386564394',
    projectId: 'cloudgreenconnect',
    authDomain: 'cloudgreenconnect.firebaseapp.com',
    storageBucket: 'cloudgreenconnect.firebasestorage.app',
    measurementId: 'G-TXRX2E658X',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCx-DmPSm0JgD8UZfK-LShJzd91G1e--Zs',
    appId: '1:638386564394:android:1774507e21073516a9c253',
    messagingSenderId: '638386564394',
    projectId: 'cloudgreenconnect',
    storageBucket: 'cloudgreenconnect.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDJHy3p3uN204HJ5yxI2-eSQwLbYi474Us',
    appId: '1:638386564394:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '638386564394',
    projectId: 'cloudgreenconnect',
    storageBucket: 'cloudgreenconnect.firebasestorage.app',
    iosBundleId: 'vn.clean.greenconnect',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDJHy3p3uN204HJ5yxI2-eSQwLbYi474Us',
    appId: '1:638386564394:ios:YOUR_MACOS_APP_ID',
    messagingSenderId: '638386564394',
    projectId: 'cloudgreenconnect',
    storageBucket: 'cloudgreenconnect.firebasestorage.app',
    iosBundleId: 'vn.clean.greenconnect',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDJHy3p3uN204HJ5yxI2-eSQwLbYi474Us',
    appId: '1:638386564394:web:adfe2613cd0c8812a9c253',
    messagingSenderId: '638386564394',
    projectId: 'cloudgreenconnect',
    authDomain: 'cloudgreenconnect.firebaseapp.com',
    storageBucket: 'cloudgreenconnect.firebasestorage.app',
    measurementId: 'G-TXRX2E658X',
  );
}
