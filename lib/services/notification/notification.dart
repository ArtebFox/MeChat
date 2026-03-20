import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // =============================
  // Initialisation
  // =============================
  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);

    // Demander la permission dès le départ
    await requestNotificationPermission();

    // Sauvegarder le token FCM
    await saveTokenToFirestore();

    // Écouter les messages FCM
    listenToFCMMessages();
  }

  // =============================
  // Permission
  // =============================
  static Future<void> requestNotificationPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print("✅ Permission accordée");
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print("⚠️ Permission provisoire");
    } else {
      print("❌ Permission refusée");
    }
  }

  // =============================
  // Gestion des Tokens
  // =============================
  static Future<void> saveTokenToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set({
        "fcmTokens": FieldValue.arrayUnion([token])
      }, SetOptions(merge: true));

      print("📱 Token enregistré : $token");
    }
  }

  static Future<void> removeTokenFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .update({
        "fcmTokens": FieldValue.arrayRemove([token])
      });

      print("🗑️ Token supprimé : $token");
    }
  }

  // =============================
  // Notifications Locales
  // =============================
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'mechat_channel',
      'MeChat Notifications',
      channelDescription: 'Notifications pour nouveaux messages',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails platformDetails =
    NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // id unique
      title,
      body,
      platformDetails,
    );
  }

  // =============================
  // Notifications pour messages de chat
  // =============================
  static void listenToChatMessages(String chatId) {
    FirebaseFirestore.instance
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .orderBy("timestamp", descending: true)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          var newMessage = change.doc.data();

          // Vérifie si le message n’est PAS envoyé par moi
          if (newMessage != null &&
              newMessage["senderId"] != FirebaseAuth.instance.currentUser!.uid) {
            showNotification(
              title: "💬 Nouveau message",
              body: newMessage["text"] ?? "",
            );
          }
        }
      }
    });
  }

  // =============================
  // Écoute des messages FCM
  // =============================
  static void listenToFCMMessages() {
    // App ouverte
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showNotification(
          title: message.notification!.title ?? "Nouveau message",
          body: message.notification!.body ?? "",
        );
      }
    });

    // Quand l’utilisateur clique sur la notif
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📂 Ouverture via notif");
      // TODO: rediriger vers la bonne page de chat
    });
  }
}
