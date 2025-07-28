import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';

import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/features/call_history/data/model/call_history.dart';

class CallHistoryController extends GetxController {
  RxBool showLoading = false.obs;
  RxBool isLoaded = false.obs;
  List<CallHistory> allCalls = <CallHistory>[].obs;
  RxList<CallHistory> filteredCalls = <CallHistory>[].obs;
  TextEditingController textController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Add listener to text controller
    textController.addListener(() {
      filterCalls(textController.text);
    });
  }

  Future<void> fetchHistory() async {
    if (isLoaded.value) {
      return;
    }
    showLoading.value = true;
    final List<CallHistory>? storedCallHistories =
        Get.find<StorageController>().getCallHistories();
    if (storedCallHistories != null && storedCallHistories.isNotEmpty) {
      allCalls = storedCallHistories;
      filteredCalls.value = storedCallHistories;

      showLoading.value = false;
      if (!isLoaded.value) {
        isLoaded.value = true;
      }
    }
    String providerId = StorageController().getStoredId();
    final response = await get(
        headers: await Get.find<JWTController>().headers(
            includeToken: true,
            isRoleProvider: true,
            includeApplicationTypeJson: false),
        Uri.parse(
            'https://consumercanadadev-hkhncfbeeudvbvcv.canadacentral-01.azurewebsites.net/aarudam/Call/GetProviderCallHistory?providerId=$providerId'));
    log('response.body: ${response.body}');
    if (response.statusCode != 200) {
      log('Error in call history API with code : ${response.statusCode}');
      showLoading.value = false;
      return;
    } else {
      List<CallHistory> callHistories = [];

      for (Map<String, dynamic> map
          in jsonDecode(response.body)['resultData']) {
        callHistories.add(CallHistory.fromJson(map));
      }
      List<CallHistory> sortedCallHistories = sortCallHistories(callHistories);
      callHistories = sortedCallHistories;
      Get.find<StorageController>().saveCallHistories(callHistories);
      showLoading.value = true;

      allCalls = callHistories;
      filteredCalls.value = callHistories; // Initialize filtered list
      showLoading.value = false;
      if (!isLoaded.value) {
        isLoaded.value = true;
      }
    }

    return;
  }

  List<CallHistory> sortCallHistories(List<CallHistory> callHistories) {
    callHistories.sort((a, b) => b.callDateTime!.compareTo(a.callDateTime!));
    return callHistories;
  }

  void filterCalls(String query) {
    if (query.isEmpty) {
      // If query is empty, show all calls
      filteredCalls.value = allCalls;
    } else {
      // Filter calls based on the query
      filteredCalls.value = allCalls
          .where((call) =>
              call.consumerName != null &&
              call.consumerName!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }
}
