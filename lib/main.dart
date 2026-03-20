import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:mechat/colors/colors.dart';
import 'package:mechat/pages/redirection_page.dart';
import 'package:provider/provider.dart';
import 'package:mechat/theme/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mechat/firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mechat/services/notification/notification.dart';

/// Handler pour les messages reçus en background
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("📩 Message reçu en background: ${message.messageId}");
}

/// Plugin local pour afficher des notifs
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

/// Setup notifications locales + FCM
Future<void> setupNotifications() async {
  // 🔐 Permissions (surtout pour iOS)
  await FirebaseMessaging.instance.requestPermission();

  // Config plugin local
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidSettings);

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // 📲 Handler pour les notifs quand l’app est au premier plan
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      flutterLocalNotificationsPlugin.show(
        message.hashCode,
        message.notification!.title,
        message.notification!.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'mechat_channel',
            'MeChat Notifications',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
    appleProvider: AppleProvider.debug,
  );

  // Handler pour messages en background
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Notifications locales + foreground handler
  await setupNotifications();

  // Sauvegarde du token, listeners, etc.
  await NotificationService.init();

  // 🚀 Lancer l'app
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MeChat',

      // 🎨 Thème clair
      theme: ThemeData(
        brightness: Brightness.light,
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(color: AppColors.thirdApp, fontSize: 20),
          backgroundColor: AppColors.PrimApp,
          iconTheme: IconThemeData(color: AppColors.thirdApp),
          actionsIconTheme: IconThemeData(color: AppColors.thirdApp),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.PrimApp,
        ),
      ),

      // 🌙 Thème sombre
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: AppColors.thirdApp),
          actionsIconTheme: IconThemeData(color: AppColors.thirdApp),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.PrimApp,
        ),
      ),

      // 🎛 Mode choisi via ThemeProvider
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: const RedirectionPage(),
    );
  }
}
