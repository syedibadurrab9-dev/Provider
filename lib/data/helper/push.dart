import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/AppConstants.dart';

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  PushNotificationService() {
    _initializeLocalNotifications();
  }

  /// Initialize local notifications (for showing notifications when the app is in foreground)
  void _initializeLocalNotifications() {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@drawable/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
    );

    // Create a notification channel for Android 8.0 and above
    _createNotificationChannel();
  }

  /// Create notification channel for Android 8.0 and above
  void _createNotificationChannel() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        '1', // Channel ID
        'Default Notifications', // Channel name
        description: 'This channel is used for default notifications', // Description
        importance: Importance.max,
        playSound: true,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  /// Initialize Firebase Messaging, request permissions, set up message listeners, and handle token refresh
  Future<void> initialize(GoRouter router) async {
    // Request permission (especially for iOS)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission for notifications');

      // Generate and print the FCM token
      await _retrieveFCMToken();

      // Listen for token refresh and handle it
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        print("FCM Token refreshed: $newToken");
        GetStorage().write(LocalConstants.Fcm_Token, newToken);
        // Send the new token to your backend, if necessary
        _sendTokenToServer(newToken);
      });
    } else {
      print('User denied notification permissions');
    }

    // Handle foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received message while in foreground: ${message.notification?.title}');
      _showNotification(message);
    });

    // Handle notification clicks (background/terminated state)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked while in background: ${message.notification?.title}');
      _handleNotificationClick(message, router);
    });

    // Handle notifications when the app is launched from a terminated state
    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print('Notification caused app to open: ${initialMessage.notification?.title}');
      _handleNotificationClick(initialMessage, router);
    }
  }

  /// Retrieve the FCM token and print/send it to your backend
  Future<void> _retrieveFCMToken() async {
    String? token = await _firebaseMessaging.getToken();
    if (token != null) {
      print("FCM Token: $token");
      GetStorage().write(LocalConstants.Fcm_Token, token);
      // Send the token to your backend, if necessary
      _sendTokenToServer(token);
    }
  }

  /// Send the token to your server (optional)
  void _sendTokenToServer(String token) {
    // Add your logic here to send the token to your backend server
    // Example: make an API call to store the token
    print("Sending token to server: $token");
  }

  /// Show local notifications when the app is in the foreground
  Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'high_importance_channel', // Channel ID
      'Default', // Channel name
      channelDescription: 'Default channel for notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      message.notification?.title,
      message.notification?.body,
      platformChannelSpecifics,
    );
  }

  /// Handle notification click to navigate to the specific route
  void _handleNotificationClick(RemoteMessage message, GoRouter router) {
    // Check if a specific route is provided in the notification's data payload
    // Use GoRouter to navigate to the route provided in the notification
    // Default redirection to the dashboard screen
    print("going to dashboard");

    router.go(RouteConstant.dashboard); // Using GoRouter for navigation
  }
}
