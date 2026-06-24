// File generated manually — replace with output from `flutterfire configure`
// when you have Firebase CLI authenticated.
//
// To generate this file automatically:
//   1. Run: firebase login
//   2. Run: flutterfire configure
//   3. This file will be overwritten with your project's config.
//
// For now, this contains a placeholder. You MUST replace the values below
// with your actual Firebase project configuration from the Firebase Console:
//   https://console.firebase.google.com → Project Settings → General → Your apps → Web app

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return web; // Use web config for Windows desktop
      case TargetPlatform.linux:
        return web; // Use web config for Linux desktop
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ┌──────────────────────────────────────────────────────────────┐
  // │  REPLACE these values with YOUR Firebase project config     │
  // │  from: https://console.firebase.google.com                  │
  // │  Project Settings → General → Your apps → Web app           │
  // └──────────────────────────────────────────────────────────────┘

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY_WEB'),
    appId: '1:319107011911:web:2dec7e58ffef2ab18e6862',
    messagingSenderId: '319107011911',
    projectId: 'lito-app-rishav',
    authDomain: 'lito-app-rishav.firebaseapp.com',
    storageBucket: 'lito-app-rishav.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY_ANDROID'),
    appId: '1:319107011911:android:065ab464051bf9728e6862',
    messagingSenderId: '319107011911',
    projectId: 'lito-app-rishav',
    storageBucket: 'lito-app-rishav.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY_IOS'),
    appId: '1:319107011911:ios:b6e23c785a901fa18e6862',
    messagingSenderId: '319107011911',
    projectId: 'lito-app-rishav',
    storageBucket: 'lito-app-rishav.firebasestorage.app',
    iosBundleId: 'com.example.lito',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY_MACOS'),
    appId: '1:319107011911:ios:b6e23c785a901fa18e6862',
    messagingSenderId: '319107011911',
    projectId: 'lito-app-rishav',
    storageBucket: 'lito-app-rishav.firebasestorage.app',
    iosBundleId: 'com.example.lito',
  );
}
