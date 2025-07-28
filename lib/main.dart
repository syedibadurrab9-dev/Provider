import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/core/controllers/init_main_controllers.dart';
import 'package:jothidam/app/core/controllers/ringtone_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';

import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/theme/themeData.dart';
import 'package:jothidam/app/core/localization/app_localization.dart';

import 'package:jothidam/app/features/app_intro/presentation/screens/splash_screen.dart';
import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';
import 'package:jothidam/app/features/calling/presentation/screens/incoming_call_screen.dart';

import 'app/core/controllers/localization_controller.dart';

@pragma("vm:entry-point")
Future<void> onFirebaseBackgroundMessage(RemoteMessage message) async {
  // await InitMainControllers().initMainControllers();

  // if (message.data['Category'] == 'Call') {
  //   await PushNotificationService().showNotification(message, true);
  // }
}

// handling local notification tap
@pragma("vm:entry-point")
void handleLocalNotificationTap(
  NotificationResponse n,
) {
  RingtoneController.stopRinging();
  Get.closeAllSnackbars();
  final Map<String, dynamic> getStoredPayload =
      StorageController().getStoredPayload();

  if (getStoredPayload['data']['Category'] == 'Call') {
    Get.to(() => IncomingCallScreen());
  } else if (getStoredPayload['data']['Category'] == 'Appointment') {
    Get.to(() => const MeetingsScreen());
  } else {
    Get.offAll(() => const SplashScreen());
  }

  if (n.input?.isNotEmpty ?? false) {
    // ignore: avoid_print
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(onFirebaseBackgroundMessage);

  // await init();

  // GoRouter router = await GoRouterInitialize().initializeRouter(fromCall: null);
  await InitMainControllers().initMainControllers();
  FirebaseMessaging.onBackgroundMessage(onFirebaseBackgroundMessage);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    AppSizes().init(context);

    // final LocalizationController localizationController = Get.find();
    final storageController = Get.find<StorageController>();

    return GetMaterialApp(
      builder: (context, child) {
        return Stack(
          children: [
            child!,
            IgnorePointer(
              child: Center(
                child: Transform.rotate(
                  angle: -0.5,
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      'V 0.0.2',
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.15),
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      defaultTransition: Transition.cupertino,
      title: 'Jothidam Provider',
      debugShowCheckedModeBanner: false,
      translations: AppLocalization(),
      locale: Locale(storageController.getLanguageLocale() ?? 'en',
          storageController.getCountryLocale() ?? 'US'),
      fallbackLocale: const Locale('en', 'US'),

      // // Set initial locale from the LocalizationController
      // locale: localizationController.currentLocale,

      // fallbackLocale: const Locale('en'),

      // localizationsDelegates: const [
      //   GlobalMaterialLocalizations.delegate,
      //   GlobalWidgetsLocalizations.delegate,
      //   GlobalCupertinoLocalizations.delegate,
      //   AppLocalizations.delegate,
      // ],
      // supportedLocales: AppLocalizations.supportedLocales,

      theme: light,
      home: const SplashScreen(),
    );
  }
}

/* 
v 0.0.1 -> build release 17 april 2025
v 0.0.2 -> 

*/
