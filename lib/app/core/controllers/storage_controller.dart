import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/features/call_history/data/model/call_history.dart';
import 'package:jothidam/app/features/meetings/data/model/calendar_date.dart';
import 'package:jothidam/app/features/meetings/data/model/meeting.dart';

class StorageController extends GetxController {
  Future<void> initStorage() async {
    await GetStorage.init();
  }

  void saveId(String id) {
    final box = GetStorage();
    box.write('loginId', id);
  }

  String getStoredId() {
    final box = GetStorage();
    String? id = box.read('loginId');

    return id ?? '';
  }

  void saveGotPayload(Map<String, dynamic> m) {
    final box = GetStorage();
    box.write('gotPayload', m);
  }

  Map<String, dynamic> getStoredPayload() {
    final box = GetStorage();
    return box.read('gotPayload') as Map<String, dynamic>;
  }

  void saveUserInfo(UserModel u) {
    final box = GetStorage();
    box.write('userModel', jsonEncode(u));
  }

  UserModel? getUserInfo() {
    final box = GetStorage();
    return UserModel.fromJson(jsonDecode(box.read('userModel')));
  }

  void saveCallHistories(List<CallHistory> callHistories) {
    final box = GetStorage();
    box.write('callHistories', jsonEncode(callHistories));
  }

  List<CallHistory>? getCallHistories() {
    final box = GetStorage();
    final storedCalls = box.read('callHistories');
    if (storedCalls == null) {
      return null;
    }
    return (jsonDecode(box.read('callHistories')) as List)
        .map((e) => CallHistory.fromJson(e))
        .toList();
  }

  void saveMeetings(List<Meeting> meetings) async {
    final box = GetStorage();
    await box.write('meetings', jsonEncode(meetings));
  }

  List<Meeting>? getMeetings() {
    final box = GetStorage();
    final String? storedMeetingsString = box.read('meetings');

    if (storedMeetingsString == null) {
      return null;
    }
    return (jsonDecode(box.read('meetings')) as List)
        .map((e) => Meeting.fromJson(e))
        .toList();
  }

  void saveDates(List<CalendarDate> dates) async {
    try {
      final box = GetStorage();
      await box.write('savedDates', jsonEncode(dates));
    } catch (e) {
      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      log('error in saving dates : $e');
    }
  }

  Future<List<CalendarDate>?> getDates() async {
    final box = GetStorage();
    final String? storedDatesString = box.read('savedDates');
    if (storedDatesString == null) {
      return null;
    }
    return (jsonDecode(await box.read('savedDates')) as List)
        .map((e) => CalendarDate.fromJson(e))
        .toList();
  }

  //Localization
  Future<void> setLanguageLocale(String value) async {
    final box = GetStorage();
    await box.write('languageCode', value);
  }

  String? getLanguageLocale() {
    final box = GetStorage();
    return box.read('languageCode');
  }

  Future<void> setCountryLocale(String value) async {
    final box = GetStorage();
    await box.write('countryCode', value);
  }

  String? getCountryLocale() {
    final box = GetStorage();
    return box.read('countryCode');
  }

  Future<bool> getIsEnglishSelected() async {
    final box = GetStorage();
    return box.read('isEnglishSelected') ?? true;
  }

  Future<void> setIsEnglishSelected(bool value) async {
    final box = GetStorage();
    await box.write('isEnglishSelected', value);
  }

  Future<void> saveAzureCode(String code) async {
    final box = GetStorage();
    await box.write('azureCode', code);
  }

  String? getAzureCode() {
    final box = GetStorage();
    return box.read('azureCode');
  }

  Future<void> saveToken(String token) async {
    final box = GetStorage();
    await box.write('token', token);
  }

  String? getToken() {
    final box = GetStorage();
    return box.read('token');
  }

  Future<void> setProviderStatus(String? value) async {
    if (value == null) return;
    final box = GetStorage();
    await box.write('providerStatus', value);
  }

  String? getProviderStatus() {
    final box = GetStorage();
    return box.read('providerStatus');
  }
}
