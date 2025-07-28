import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/customWidgets/customSnackbar.dart';

class ApiChecker {
  static void checkApi(Response response, BuildContext context) {
    // Check if the status code is 401 (Unauthorized)
    if (response.statusCode == 401) {
      // Clear local data in GetStorage

      // Show snackbar for unauthorized access
      showCustomSnackBar(
        context: context,
        text: 'Session expired. Please log in again.',
        duration: const Duration(seconds: 3),
      );
      GetStorage box = Get.find();
      box.erase();
      Get.deleteAll();
      context.go('/login');
    }
    // Handle other error status codes (Not 200 or 201)
    else if (response.statusCode != 200 && response.statusCode != 201) {
      String errorMessage = _extractErrorMessage(response.body);
      showCustomSnackBar(
        context: context,
        text: errorMessage,
        duration: const Duration(seconds: 3),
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
