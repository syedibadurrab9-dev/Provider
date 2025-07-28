import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/going_to_dashboard_dialog.dart';

class CallEventsController {
  RxBool sendingFeedback = false.obs;
  TextEditingController callFeedbackDescriptionController =
      TextEditingController();
  static Future<void> submitCallLog(
      String type, String message, String callId) async {
    try {
      final response = await post(
          headers: await Get.find<JWTController>().headers(
              includeToken: true,
              isRoleProvider: true,
              includeApplicationTypeJson: true),
          Uri.parse(
              'https://consumercanadadev-hkhncfbeeudvbvcv.canadacentral-01.azurewebsites.net/aarudam/Call/AddCallLog'),
          body: jsonEncode(
              {"callId": callId, "logType": type, "logMessage": message}));
      log('${jsonEncode({
            "callId": callId,
            "logType": type,
            "logMessage": message
          })}');
      log('${response.statusCode}');
    } catch (e) {
      Get.closeCurrentSnackbar().then((value) {
        Snack.show(
          title: 'Error sending logs',
          message: 'Technical info : ${e.toString()}',
          persistant: false,
          bgColor: Colors.red,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 5),
        );
      });
    }
  }

  Future<void> sendFeedback(Map<String, dynamic> feedback) async {
    log(feedback.toString());

    final url = Uri.parse(
        'https://consumercanadadev-hkhncfbeeudvbvcv.canadacentral-01.azurewebsites.net/aarudam/Call/AddCallFeedback');
    if (kDebugMode) {
      print('url is: $url');
    }

    try {
      final response = await post(url,
          headers: await Get.find<JWTController>().headers(
              includeToken: true,
              isRoleProvider: true,
              includeApplicationTypeJson: true),
          body: jsonEncode(feedback));

      // Log the raw response
      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
      }
      if (kDebugMode) {
        print('Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        sendingFeedback.value = false;
        Get.back();
        Get.snackbar('Success', 'Feedback sent successfully',
            colorText: Colors.white,
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5));
        await Future.delayed(Duration(milliseconds: 500));
        Get.dialog(const GoingToDashboardDialog());

        // Check if responseData is not empty
        if (responseData.isEmpty) {
          sendingFeedback.value = false;
          throw Exception('Error: Empty response data');
        }
      } else {
        sendingFeedback.value = false;
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception('Error: ${errorData['title']}');
      }
    } catch (e) {
      sendingFeedback.value = false;
      if (kDebugMode) {
        print('Error: $e');
      }
      throw Exception('Error: $e');
    }
  }
}
