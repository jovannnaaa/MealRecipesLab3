import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../screens/meal_details.dart';
import 'api_service.dart';


class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// Used to open a screen from a notification tap (outside of any widget).
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Skopje'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (_) => openRandomRecipe(),
    );

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }


  /// Opens the "recipe of the day" (random recipe) screen.
  Future<void> openRandomRecipe() async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    try {
      final meal = await ApiService().getRandomMeal();
      navigator.push(
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(mealId: meal.id, initialMeal: meal),
        ),
      );
    } catch (error) {
      debugPrint('Could not open random recipe: $error');
    }
  }

  /// If the app was started by tapping the daily reminder, open the recipe.
  Future<void> handleLaunchFromNotification() async {
    final details = await _notifications.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      await openRandomRecipe();
    }
  }

  Future<void> showNotification(String title, String body) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'firebase_message_channel',
        'Firebase известувања',
        channelDescription: 'Push известувања од Firebase',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _notifications.show(2, title, body, details);
  }

  Future<void> scheduleDailyReminder() async {
    final hour = 19;
    final minute = 0;

    var scheduledDate = _nextInstanceOfTime(hour, minute);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_recipe_channel',
        'Дневен рецепт',
        channelDescription: 'Дневен потсетник за рецепт на денот',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.zonedSchedule(
      1,
      'Време е за рецепт на денот! 🍽️',
      'Отвори ја апликацијата и откриј нов случаен рецепт.',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
