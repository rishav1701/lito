import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool isFirebaseConfigured = true;
  if (DefaultFirebaseOptions.currentPlatform.apiKey.isEmpty ||
      DefaultFirebaseOptions.currentPlatform.apiKey == 'YOUR_API_KEY') {
    isFirebaseConfigured = false;
  }

  if (isFirebaseConfigured) {
    try {
      // Initialize Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Initialize notifications (no-op stub on web)
      await NotificationService.instance.initialize();
      await NotificationService.instance.requestPermissions();
    } catch (e) {
      isFirebaseConfigured = false;
    }
  }

  runApp(
    ProviderScope(
      child: LitoApp(isFirebaseConfigured: isFirebaseConfigured),
    ),
  );
}
