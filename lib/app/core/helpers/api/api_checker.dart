import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:jothidam/app/core/widgets/customSnackbar.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/auth/presentation/screens/login_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';

class ApiChecker {
  static void checkApi(Response response) {
    // Check if the status code is 401 (Unauthorized)
    if (response.statusCode == 401) {
      // Clear local data in GetStorage

      // Show snackbar for unauthorized access
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error',
          message: 'Session expired, please login again',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 15),
        );
      });
      GetStorage box = Get.find();
      box.erase();
      // Get.deleteAll();
      // Get.offAll(() => LoginScreen());
      Get.offAll(() => NewLoginScreen());
    }
    // Handle other error status codes (Not 200 or 201)
    else if (response.statusCode != 200 && response.statusCode != 201) {
      String errorMessage = _extractErrorMessage(response.body);
      log('API Error: $errorMessage');
      Snack.show(
        persistant: false,
        title: 'Error',
        message: errorMessage,
        bgColor: Colors.red,
      );
    }
  }

  static String _extractErrorMessage(Map<String, dynamic> responseBody) {
    // Check if the response contains the standard error structure with "errors"
    if (responseBody.containsKey('errors')) {
      final errors = responseBody['errors'] as Map<String, dynamic>;
      List<String> errorMessages = [];

      errors.forEach((key, value) {
        if (value is List) {
          errorMessages.addAll(value.cast<String>());
        } else if (value is String) {
          errorMessages.add(value);
        }
      });

      return errorMessages.join('\n');
    }
    // Handle custom error structure with "Message"
    else if (responseBody.containsKey('Message')) {
      return responseBody['Message'] ?? 'Something went wrong!';
    }
    // Fallback error message
    return 'Something went wrong!';
  }
}
