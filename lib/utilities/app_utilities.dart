import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/controllers/dashboard_controller.dart';
import 'package:jothidam/data/model/login_model.dart';
import 'package:jothidam/data/model/user_model.dart';
import 'package:jothidam/data/respository/account_setup_repo.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/utilities/debug.dart';

import '../data/respository/auth_repo.dart';
import 'dimensions.dart';
import 'fontsizes.dart';

String formatDate(DateTime pickedDate, {String? format}) {
  final DateFormat formatter = DateFormat(format ?? 'EEEE, dd MMMM yyyy');
  return formatter.format(pickedDate);
}

bool checkEmail(String text) {
  final RegExp regex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$");
  final RegExp consecutiveSpecialChars = RegExp(r"([.!_%-])\1");
  final parts = text.split('@').last;
  if (regex.hasMatch(text) && !consecutiveSpecialChars.hasMatch(text) && parts.length >= 7) {
    return true;
  } else {
    return false;
  }
}

// Future<String> determineUserNavigationPath(UserModel userModel) async {
//   AccountSetupRepo _accountSetupRepo = Get.find();
//
//   // If userModel.name is not null and not empty, save the user data
//   if (userModel.name != null && userModel.name!.isNotEmpty) {
//     _accountSetupRepo.saveUserData(userModel); // Save the user data
//
//     // Check user status
//     if (userModel.status == null ||
//         userModel.status == "Pending" ||
//         userModel.status == "Rejected") {
//       return '/VerificationSuccessPage'; // Go to verification page if status is null or 'false'
//     } else if (userModel.status == 'Approved') {
//       // Check if the providerPercentage exists or is null
//       if (userModel.providerPercentage == null || userModel.providerPercentage!.isEmpty) {
//         return '/accountSetup2'; // Go to account setup 2 if percentage is missing
//       } else {
//         return '/dashboard'; // Go to dashboard if percentage is available
//       }
//     }
//   }
//
//   // If user name is null or empty, go to account setup
//   return '/accountSetup';
// }

Future<String> determineUserNavigationPath(LoginModel loginModel) async {
  debug("loginModel.isFirstOnBoardingCompleted ${loginModel.isFirstOnBoardingCompleted}");
  if (loginModel.isFirstOnBoardingCompleted == true &&
      loginModel.isSecondOnBoardingCompleted == true) {
    DashboardController cont = Get.find();
    cont.initializeData();
    return RouteConstant.dashboard; // Navigate to first onboarding if not completed
  }
  // Check if first onboarding is completed
  if (loginModel.isFirstOnBoardingCompleted == null ||
      loginModel.isFirstOnBoardingCompleted == false) {
    return RouteConstant.accountSetup; // Navigate to first onboarding if not completed
  }

  // Check if second onboarding is completed
  if (loginModel.isSecondOnBoardingCompleted == null ||
      loginModel.isSecondOnBoardingCompleted == false) {
    return RouteConstant
        .verificationSuccessPage; // Navigate to verification page if second onboarding not completed
  }

  return RouteConstant.login;
}

void customSnackBar(BuildContext context, Color bgColor, Color textColor, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.PADDING_SIZE_16, vertical: Dimensions.PADDING_SIZE_24),
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
      content: Text(
        message,
        style: FontSize.txt14_500.copyWith(color: textColor),
      )));
}

void customGetSnackBar(Color bgColor, Color textColor, String message, String head) {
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
    String inputTimezone = "America/New_York"; // Replace with your time zone
    // Parse the time string to a DateTime object
    DateFormat timeFormat = DateFormat("HH:mm");
    DateTime localTime = timeFormat.parse(timeString);

    // Create a DateTime with today's date and the parsed time
    DateTime now = DateTime.now().toLocal();
    localTime = DateTime(now.year, now.month, now.day, localTime.hour, localTime.minute);

    // Convert the local time to UTC
    DateTime utcTime = localTime.toUtc();

    print("Local Time: $localTime");
    print("UTC Time: $utcTime");
    String formattedTime = DateFormat.Hm().format(utcTime);
    return formattedTime;
  } catch (e) {
    throw FormatException('Invalid time format. Please use HH:MM format.');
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
