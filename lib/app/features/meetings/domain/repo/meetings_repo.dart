import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';

import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/features/meetings/data/model/custom_dateTime.dart';
import 'package:jothidam/app/features/meetings/data/model/meeting.dart';

class MeetingsRepo {
  Future<void> purposeNewTime(Meeting meeting, CustomDatetime newTime) async {
    final String providerId = StorageController().getStoredId();
    final UserModel userModel = UserModel.fromJson(
        jsonDecode(GetStorage().read(LocalConstants.AccountSetup)));
    final String providername = userModel.name ?? 'no name';

    log(jsonEncode({
      'appointmentId': meeting.id,
      'providerId': providerId,
      'appointmentDate': newTime.date.toIso8601String(),
      'from': '${newTime.startHour}:${newTime.startMinute}',
      'to': '${newTime.endHour}:${newTime.endMinute}',
      'day': getDay(newTime.date.weekday),
      'providerName': providername
    }));

    final response = await put(
        Uri.parse(
            '${ApiConstants.baseUrl}/provider/BookAppointment/ProposedNewTime'),
        headers: await Get.find<JWTController>().headers(
            includeToken: true,
            isRoleProvider: true,
            includeApplicationTypeJson: true),
        body: jsonEncode({
          'appointmentId': meeting.id,
          'providerId': providerId,
          'appointmentDate': newTime.date.toIso8601String(),
          'from': '${newTime.startHour}:${newTime.startMinute}',
          'to': '${newTime.endHour}:${newTime.endMinute}',
          'day': getDay(newTime.date.weekday),
          'providerName': providername
        }));
    if (response.statusCode >= 200 && response.statusCode <= 300) {
      Get.back();

      Snack.show(
          title: 'Processed',
          message: 'New time is purposed to ${meeting.consumerName}',
          persistant: false,
          duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.TOP,
          icon: Icons.done);
    } else {
      Get.back();

      Snack.show(
          title: 'Processing error',
          message: 'Unable to purpose a new time now, please try again later. ',
          persistant: false,
          duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.TOP,
          bgColor: Colors.red,
          icon: Icons.cancel);
    }
  }

  Future<List<Meeting>> getAppointmentsFromRepo(String providerId) async {
    String url =
        '${ApiConstants.baseUrl}/provider/BookAppointment/GetPendingAppointments?ProviderId=$providerId';
    final response = await get(Uri.parse(url));
    log('Getting appointments response : ${response.body}');
    final List? gotAppointments =
        jsonDecode(response.body)['resultData'] as List?;

    if (gotAppointments != null) {
      List<Meeting> allMeetings = gotAppointments.map(
        (e) {
          return Meeting.fromJson(e);
        },
      ).toList();
      List<Meeting> sortedMeetings = sortMeetings(allMeetings);
      allMeetings = sortedMeetings;
      log('sorted meetings : ${allMeetings.length}');
      return allMeetings;
    } else {
      return [];
    }
  }

  List<Meeting> sortMeetings(List<Meeting> sortedMeetings) {
    sortedMeetings
        .sort((a, b) => b.appointmentDate!.compareTo(a.appointmentDate!));
    return sortedMeetings;
  }

  Future<bool> updateAppointmentStatus(Meeting meetingInfo, int status) async {
    //1 for pending
    //2 for accepted
    //3 for rejected
    // 4 expired
    // 5 new time

    const String url =
        '${ApiConstants.baseUrl}/provider/BookAppointment/UpdateAppointmentStatus';
    final Map<String, String> header = await Get.find<JWTController>().headers(
        includeToken: true,
        isRoleProvider: true,
        includeApplicationTypeJson: true);

    final response = await put(Uri.parse(url),
        headers: header,
        body: jsonEncode({"appointmentId": meetingInfo.id, "status": status}));
    if (response.statusCode >= 200 || response.statusCode <= 300) {
      return true;
    } else {
      return false;
    }
  }
}

String getDay(int day) {
  switch (day) {
    case 1:
      return 'Mon';
    case 2:
      return 'Tue';
    case 3:
      return 'Wed';
    case 4:
      return 'Thu';
    case 5:
      return 'Fri';
    case 6:
      return 'Sat';
    default:
      return 'Sun';
  }
}
