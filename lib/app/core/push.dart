import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';

import 'package:jothidam/app/core/controllers/ringtone_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/app_intro/presentation/screens/splash_screen.dart';
import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';
import 'package:jothidam/app/features/calling/presentation/screens/incoming_call_screen.dart';
import '../../main.dart';

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  /// Initialize local notifications (for showing notifications when the app is in foreground)
  void initializeLocalNotifications() {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        handleLocalNotificationTap(details);
      },
    );

    // Create a notification channel for Android 8.0 and above
    _createNotificationChannel();
  }

  /// Create notification channel for Android 8.0 and above
  void _createNotificationChannel() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel', // Channel ID
        'Default Notifications', // Channel name
        description: 'This channel is used for default notifications',
        // Description
        importance: Importance.max,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  /// Initialize Firebase Messaging, request permissions, set up message listeners, and handle token refresh
  Future<void> initialize() async {
    // Request permission (especially for iOS)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Generate and print the FCM token
      await retrieveFCMToken();

      // Listen for token refresh and handle it
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        GetStorage().write(LocalConstants.Fcm_Token, newToken);
        // Send the new token to your backend, if necessary
        _sendTokenToServer(newToken);
      });
    } else {}

    // // Handle notification clicks (background/terminated state)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      RingtoneController.stopRinging();
      Get.closeAllSnackbars();
      handleNotificationClick(message);
    });

    // Handle foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showNotification(message, false); //! DONOT DELETE
    });

    // // Handle notifications when the app is launched from a terminated state
    // RemoteMessage? initialMessage =
    //     await _firebaseMessaging.getInitialMessage();

    // if (initialMessage != null) { //!DO NOT DELETE THESE LINES YET

    //   _handleNotificationClick(initialMessage, router);
    // }
  }

  /// Retrieve the FCM token and print/send it to your backend
  Future<void> retrieveFCMToken() async {
    String? token = await _firebaseMessaging.getToken();
    String storedToken = GetStorage().read(LocalConstants.Fcm_Token) ?? '';

    if (token != null) {
      GetStorage().write(LocalConstants.Fcm_Token, token);
      _sendTokenToServer(token);

      // Send the token to your backend, if necessary
    }
  }

  /// Send the token to your server (optional)
  void _sendTokenToServer(String token) async {
    await Future.delayed(const Duration(seconds: 5));
    final String providerId = StorageController().getStoredId();
    if (providerId != '') {
      put(Uri.parse('${ApiConstants.baseUrl}/UpdateFcmToken'), //TODO:
          headers: await Get.find<JWTController>()
              .headers(includeToken: true, isRoleProvider: true),
          body: jsonEncode({'userId': providerId, 'fcmToken': token}));
    }
  }

  /// Show local notifications when the app is in the foreground
  Future<void> showNotification(
      RemoteMessage message, bool fromBackground) async {
    log(message.data.toString());
    AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'high_importance_channel', // Channel ID
      'Default', // Channel name
      channelDescription: 'Default channel for notifications',
      importance: Importance.max,
      priority: Priority.high,
      ongoing: message.data['Category'] == 'Call' ? true : false,
      category: message.data['Category'] == 'Call'
          ? AndroidNotificationCategory.call
          : AndroidNotificationCategory.reminder,
    );

    NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    if (!fromBackground && message.data['Category'] == 'Call') {
      Snack.show(
        title: 'Incoming Call',
        message: 'Incoming call from consumer',
        persistant: false,
        duration: const Duration(seconds: 30),
        showButton: true,
        icon: Icons.call,
        buttonText: 'Tap to view',
        onPressed: () => Get.closeCurrentSnackbar().then((val) {
          flutterLocalNotificationsPlugin.cancelAll();
          RingtoneController.stopRinging();
          Get.to(() => IncomingCallScreen());
        }),
      );
    }

    StorageController().saveGotPayload({
      'title': message.notification?.title,
      'body': message.notification?.body,
      'data': message.data,
    });
    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      message.notification?.title,

      'Tap to see more info',

      platformChannelSpecifics,
    );
    if (message.data['Category'] == 'Call') {
      RingtoneController.startRinging();
    }
  }

  /// Handle notification click to navigate to the specific route
  void handleNotificationClick(
    RemoteMessage message,
  ) async {
    if (message.data['Category'] != null ||
        message.data['Category'] != 'General') {
      StorageController().saveGotPayload({
        'title': message.notification?.title ?? '',
        'body': message.notification?.body ?? '',
        'data': message.data
      });
    }
    RingtoneController.stopRinging();

    final Map<String, dynamic> getStoredPayload =
        StorageController().getStoredPayload();
    if (getStoredPayload['data']['Category'] == 'Call') {
      Get.to(() => IncomingCallScreen());
    } else if (getStoredPayload['data']['Category'] == 'Appointment') {
      Get.to(() => const MeetingsScreen());
    } else {
      Get.offAll(() => const SplashScreen());
    }
  }
}
