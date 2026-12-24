import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FirebaseService {
  static bool isInitialized = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      isInitialized = true;

      // Push notifications: the console can send to the "daily_recipe" topic
      // (or to this device's token) to remind the user about the recipe of the day.
      await FirebaseMessaging.instance.subscribeToTopic('daily_recipe');
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM token: $token');

      // Tapping a push notification (app in background) opens the random recipe.
      FirebaseMessaging.onMessageOpenedApp.listen((_) {
        NotificationService.instance.openRandomRecipe();
      });
      // Tapping a push notification that started the app (app was terminated).
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NotificationService.instance.openRandomRecipe();
        });
      }
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification != null) {
          NotificationService.instance.showNotification(
            notification.title ?? 'Meal Recipes',
            notification.body ?? 'Имате ново известување.',
          );
        }
      });
    } catch (error) {
      // Firebase becomes active after adding the project's Firebase configuration.
      debugPrint('Firebase is not configured yet: $error');
    }
  }
}
