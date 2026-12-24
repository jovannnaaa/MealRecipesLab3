import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home.dart';
import 'screens/meals.dart';
import 'services/favorites_service.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FavoritesService.instance.loadFavorites();
  await FirebaseService.initialize();

  try {
    await NotificationService.instance.initialize();
    await NotificationService.instance.scheduleDailyReminder();
  } catch (error) {
    debugPrint('Notifications could not be scheduled: $error');
  }

  runApp(const MyApp());

  // If the app was opened by tapping the daily reminder, show the random recipe.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NotificationService.instance.handleLaunchFromNotification();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Recipes',
      debugShowCheckedModeBanner: false,
      navigatorKey: NotificationService.navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE66B45),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFAF6),
        textTheme: GoogleFonts.montserratTextTheme(),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/meals') {
          final category = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => MealsScreen(category: category),
          );
        }
        return null;
      },
    );
  }
}

