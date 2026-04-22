import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Notifications locales uniquement sur Android
  final FlutterLocalNotificationsPlugin _local =
    FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'porte_alerts',
    'Alertes Porte Intelligente',
    description: 'Notifications de securite',
    importance: Importance.high,
  );

  Future<void> initialize() async {

    // Demander la permission
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Notifications locales seulement sur Android/iOS
    // Sur Chrome/Web, on les ignore complètement
    if (!kIsWeb) {
      const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);

      await _local.initialize(
        settings: initSettings,
      );

      await _local
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }

    // Notifications Firebase — fonctionnent sur toutes plateformes
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      print('Notification reçue: ${msg.notification?.title}');
      // Sur Android : afficher la notification visuelle
      if (!kIsWeb) {
        _show(msg);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      print('App ouverte via notif: ${msg.data}');
    });

    // Token FCM — fonctionne sur toutes plateformes
    try {
      final String? token = await _fcm.getToken();
      print('=== TOKEN FCM: $token ===');
    } catch (e) {
      print('Token FCM non disponible sur cette plateforme: $e');
    }

    // Topic — peut échouer sur web, on ignore l'erreur
    try {
      await _fcm.subscribeToTopic('alertes_porte');
    } catch (e) {
      print('subscribeToTopic non supporté sur web: $e');
    }
  }

  Future<void> _show(RemoteMessage message) async {
    if (kIsWeb) return; // sécurité supplémentaire
    final RemoteNotification? n = message.notification;
    if (n == null) return;

    await _local.show(
      id: n.hashCode,
      title: n.title ?? 'Alerte Porte',
      body: n.body ?? 'Verifiez votre porte',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          enableVibration: true,
        ),
      ),
    );
  }
}


