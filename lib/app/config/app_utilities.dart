import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/screens/account_setup.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/pending_verification.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/verification_success.dart';
import 'package:jothidam/app/config/cache/auth/presentation/screens/login_screen.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/config/cache/auth/data/models/login_model.dart';
import 'package:jothidam/app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';

import 'dimensions.dart';
import 'fontsizes.dart';

String formatDate(DateTime pickedDate, {String? format}) {
  final DateFormat formatter = DateFormat(format ?? 'EEEE, dd MMMM yyyy');
  return formatter.format(pickedDate);
}

bool checkEmail(String text) {
  final RegExp regex =
      RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$");
  final RegExp consecutiveSpecialChars = RegExp(r"([.!_%-])\1");
  final parts = text.split('@').last;
  if (regex.hasMatch(text) &&
      !consecutiveSpecialChars.hasMatch(text) &&
      parts.length >= 7) {
    return true;
  } else {
    return false;
  }
}

Future<void> determineUserNavigationPath(LoginModel loginModel) async {
  // debug(
  //     "loginModel.isFirstOnBoardingCompleted ${loginModel.isFirstOnBoardingCompleted}");
  if (loginModel.isFirstOnBoardingCompleted == true &&
      loginModel.isSecondOnBoardingCompleted == true) {
    DashboardController cont = Get.find();
    cont.initializeData();

    Get.offAll(
        transition: Transition.downToUp,
        duration: const Duration(milliseconds: 600),
        () => const DashboardScreen());

    return;
  }
  // Check if first onboarding is completed
  if (loginModel.isFirstOnBoardingCompleted == null ||
      loginModel.isFirstOnBoardingCompleted == false) {
    Get.offAll(() => const AccountSetupProvider());
    return;
  }
  if (StorageController().getProviderStatus() != null) {
    if (StorageController().getProviderStatus() == 'Pending') {
      Get.offAll(() => PendingVerificationScreen(
            title: 'You are almost there',
            reason: 'We are reviewing your profile, please check back later.',
          ));
      return;
    } else if (StorageController().getProviderStatus() == 'Rejected') {
      Get.offAll(() => PendingVerificationScreen(
            title: 'Your profile has been rejected',
            reason: 'Please contact us at\nabc@gmail.com for more information.',
          ));
      return;
    } else if (StorageController().getProviderStatus() == 'Approved' &&
        (loginModel.isSecondOnBoardingCompleted == false ||
            loginModel.isSecondOnBoardingCompleted == null)) {
      Get.offAll(() => VerificationSuccessPage());
      return;
    }

    // Check if second onboarding is completed
    // if (loginModel.isSecondOnBoardingCompleted == null ||
    //     loginModel.isSecondOnBoardingCompleted == false) {
    //   Get.offAll(() => const VerificationSuccessPage());
    //   return;
    // }

    // Get.offAll(() => LoginScreen());
    Get.offAll(() => NewLoginScreen());
  }

  void customSnackBar(
      BuildContext context, Color bgColor, Color textColor, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: bgColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        margin: const EdgeInsets.symmetric(
            horizontal: Dimensions.PADDING_SIZE_16,
            vertical: Dimensions.PADDING_SIZE_24),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: FontSize.txt14_500.copyWith(color: textColor),
        )));
  }

  void customGetSnackBar(
      Color bgColor, Color textColor, String message, String head) {
    Get.snackbar(
      head,
      message,
      colorText: textColor,
      backgroundColor: bgColor,
      borderRadius: 12,
      snackPosition: SnackPosition.BOTTOM,
      snackStyle: SnackStyle.FLOATING,
    );
  }

  String convertStringToUtcTime(String timeString) {
    try {
      // Parse the time string in 24-hour format (HH:MM)// Input time string in 24-hour format
      //  String inputTimezone = "America/New_York"; // Replace with your time zone
      // Parse the time string to a DateTime object
      DateFormat timeFormat = DateFormat("HH:mm");
      DateTime localTime = timeFormat.parse(timeString);

      // Create a DateTime with today's date and the parsed time
      DateTime now = DateTime.now().toLocal();
      localTime = DateTime(
          now.year, now.month, now.day, localTime.hour, localTime.minute);

      // Convert the local time to UTC
      DateTime utcTime = localTime.toUtc();

      String formattedTime = DateFormat.Hm().format(utcTime);
      return formattedTime;
    } catch (e) {
      throw const FormatException(
          'Invalid time format. Please use HH:MM format.');
    }
  }

  String convertTo12HourFormat(String time24, {bool is12 = true}) {
    DateTime now = DateTime.now();
    String dateTimeString =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} $time24:00.000Z";
    DateTime utcDateTime = DateTime.parse(dateTimeString).toLocal();
    String formattedTime = DateFormat.Hm().format(utcDateTime);
    // Split the input string into hours and minutes
    List<String> parts = formattedTime.split(':');
    int hour = int.parse(parts[0]);
    int minute = int.parse(parts[1]);
    // Determine AM/PM and adjust hour for 12-hour format
    String period = hour >= 12 ? 'PM' : 'AM';
    if (hour == 0) {
      hour = 12;
    } else if (hour > 12) {
      hour -= 12;
    }
    // Format the hour and minute as a string
    String hourString = hour.toString();
    String minuteString = minute.toString().padLeft(2, '0');
    // Return the formatted time string
    return is12 ? '$hourString:$minuteString $period' : formattedTime;
  }
}
