import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';

import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/features/manage_avalibility/data/model/availability.dart';

import 'package:jothidam/app/features/meetings/data/model/book_astrologer_model.dart';
import 'package:jothidam/app/features/meetings/data/model/calendar_date.dart';
import 'package:jothidam/app/features/meetings/data/model/custom_dateTime.dart';
import 'package:jothidam/app/features/meetings/data/model/meeting.dart';

import 'package:jothidam/app/features/meetings/domain/repo/meetings_repo.dart';

class MyMeetingsController extends GetxController {
  // Date variables
  var selectedDate = DateTime.now().obs;
  var focusedDate = DateTime.now().obs;
  var pageController = PageController().obs;
  var isAvailable = true.obs;
  RxInt pageIndex = 0.obs;
  Rx<BookAstrologerModel> bookAstrologerModelObj = BookAstrologerModel().obs;
  RxBool changingAvailabilityStatus = false.obs;

  // Meeting data for each date
  var meetings = <String, List<Meeting>>{}.obs;

  RxList<Meeting> gotMeetings = <Meeting>[].obs;
  RxList<Meeting> meetingsForDateTime = <Meeting>[].obs;
  RxString showingMonth = ''.obs;
  RxString showingYear = ''.obs;
  var selectedSlotFrom = ''.obs;
  var selectedSlotTo = ''.obs;
  var selectedDay = ''.obs;
  Rx<bool> isSlotSelected = false.obs;

  // Initialize and fetch meetings for the current date

  //custom dates Calendar list
  List<CalendarDate> calendarDates = [];
  List<Widget> weekDaysRows = [];
  List<DateTime> datesToFindMonth = [];
  List<Availability> availabilityList = [];

  void setSelectedSlot({
    required String from,
    required String to,
    required String day,
  }) {
    selectedSlotFrom.value = from;
    selectedSlotTo.value = to;
    selectedDay.value = day;
  }

  void clearSelectedSlot() {
    isSlotSelected.value = false;
    selectedSlotFrom.value = '';
    selectedSlotTo.value = '';
    selectedDay.value = '';
  }

  bool isTimeSlotValid(TimeOfDay start, TimeOfDay end) {
    // Convert to minutes for easier comparison
    int startMinutes = start.hour * 60 + start.minute;
    int endMinutes = end.hour * 60 + end.minute;

    // Check if end time is before start time
    if (endMinutes <= startMinutes) {
      return false;
    }

    // Calculate time difference in minutes
    int diffMinutes = endMinutes - startMinutes;

    // Check if difference is within 1 hour range
    return diffMinutes >= 60 && diffMinutes <= 60;
  }

  Future<void> toggleAvailability(bool value) async {
    changingAvailabilityStatus.value = true;
    update(['availabilitySwitch']);
    isAvailable.value = value;
    final String providerId = StorageController().getStoredId();
    const String url =
        '${ApiConstants.baseUrl}/Provider/ProviderProfile/set-provider-availability';
    try {
      final response = await put(
          Uri.parse(
            url,
          ),
          headers: await Get.find<JWTController>().headers(
              includeToken: true,
              isRoleProvider: true,
              includeApplicationTypeJson: true),
          body: jsonEncode({
            'providerId': providerId,
            'isAvailable': isAvailable.value,
          }));
      if (response.statusCode == 200) {
        log(response.body);
        changingAvailabilityStatus.value = false;
        update(['availabilitySwitch']);
      } else {
        isAvailable.value = !isAvailable.value;
        changingAvailabilityStatus.value = false;
        update(['availabilitySwitch']);
      }
    } catch (e) {
      isAvailable.value = !isAvailable.value;
      log('Error in setting availability $e');
      changingAvailabilityStatus.value = false;
      update(['availabilitySwitch']);
    }
  }

  Future<void> fetchAvailabilities(DateTime selectedDate) async {
    availabilityList = [];
    final String day = DatetimeFormatter.getDay(selectedDate.weekday);

    log('Day is $day');
    const String url =
        '${ApiConstants.baseUrl}/ProviderProfile/GetAvailabilities?providerId=';
    final String providerId = StorageController().getStoredId();

    final response = await get(Uri.parse('$url$providerId&date=$day'));
    log(response.body);
    final List? availabilities =
        jsonDecode(response.body)['resultData'] as List?;

    if (availabilities != null && availabilities.isNotEmpty) {
      for (Map<String, dynamic> map in availabilities) {
        availabilityList.add(Availability.fromJson(map));
      }
    }
    log('new availability length ${availabilityList.length}');
  }

  Future<void> proposeNewTime(
      Meeting meeting, CustomDatetime newDateTime) async {
    await MeetingsRepo().purposeNewTime(
      meeting,
      newDateTime,
    );
    refreshMeetingsPage();
  }

  void findMonthFromDates(List<DateTime> dates) {
    int month = -1;
    int year = -1;
    for (int i = 0; i < 6; i++) {
      if (dates[i].day > dates[i + 1].day) {
        month = dates[i + 1].month;
        year = dates[i + 1].year;
        return;
      }
    }
    if (month == -1 || year == -1) {
      month = dates.first.month;
      year = dates.first.year;
    }
    log('Month is $month and Year is $year');
    showingMonth.value = DatetimeFormatter.getMonthName(month);
    showingYear.value = year.toString();
  }

  void refreshMeetingsPage() async {
    update(['meetings', 'meetingList']);
  }

  Future<void> getAllAppointments() async {
    List<Meeting>? storedMeetings = StorageController().getMeetings();
    if (storedMeetings != null && storedMeetings.isNotEmpty) {
      gotMeetings.value = storedMeetings;
    }
    getMeetingsFromServer();
  }

  Future<void> getMeetingsFromServer() async {
    String providerId = StorageController().getStoredId();
    gotMeetings.value =
        await MeetingsRepo().getAppointmentsFromRepo(providerId);
    meetingsForDateTime.value = gotMeetings;
    log(jsonEncode(gotMeetings));
    refreshMeetingsPage();
  }

  @override
  void onInit() async {
    int weekIndex = calculateWeekIndex(selectedDate.value);

    // Ensure the PageController is attached to a PageView before calling jumpToPage
    if (pageController.value.hasClients) {
      pageController.value.jumpToPage(weekIndex);
    } else {
      // Optionally, listen to changes in pageController if it isn't attached yet
      Future.delayed(Duration.zero, () {
        if (pageController.value.hasClients) {
          pageController.value.jumpToPage(weekIndex);
        }
      });
    }

    // Load meetings for today's date
    update(['meetings']);
    //getMeetingsFromServer();
    update(['meetings']);
    // getMeetingsForDate(selectedDate.value);
    super.onInit();
  }

  int calculateWeekIndex(DateTime date) {
    DateTime firstDayOfTheYear = DateTime(date.year, 1, 1);
    int daysDifference = date.difference(firstDayOfTheYear).inDays;
    return (daysDifference ~/ 7); // Calculate the week index
  }

  // Fetch meetings for a specific date
  void getMeetingsForDate(DateTime date) {
    // final dateKey = DateFormat('yyyy-MM-dd').format(date);

    // meetings[dateKey] = [];
    String formatedDate = date.toString().split(' ')[0];
    meetingsForDateTime.value = [];

    for (int i = 0; i < gotMeetings.length; i++) {
      if (gotMeetings[i].appointmentDate.toString().split('T')[0] ==
          formatedDate) {
        meetingsForDateTime.add(gotMeetings[i]);
      }
    }

    refreshMeetingsPage();
  }

  // Show full-screen calendar to select a date
  void showFullScreenCalendar(BuildContext context) {
    showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    ).then((pickedDate) {
      if (pickedDate != null && pickedDate != selectedDate.value) {
        selectDate(pickedDate);
      }
    });
  }

  // Select a date from the week view or calendar
  void selectDate(DateTime date) {
    log('Selected date time : $date');

    selectedDate.value = date;
    // focusedDate.value =
    //     date; // Update focusedDate as well to refresh the top bar

    getMeetingsForDate(date); // Fetch the meetings for the new date
    update(['focusedDate', 'weekSelector', 'meetings']); // Ensure UI updates
  }

  // Start of the week calculation (e.g., Monday as the start)
  DateTime startOfWeek(DateTime date) {
    int difference = date.weekday - 1; // 1 = Monday
    return date.subtract(Duration(days: difference));
  }

  // Jump to the corresponding week when the page is changed
  void jumpToWeek(int index) {
    log('page index $index');
    if (index > pageIndex.value) {
      pageIndex.value = index;
      // DateTime newFocusedDate =
      //     focusedDate.value.add(Duration(days: index * 7));
      // focusedDate.value = newFocusedDate;
      update(['weekSelector', 'focusedDate']);
    } else {
      pageIndex.value = index;
      // DateTime newFocusedDate =
      //     focusedDate.value.subtract(Duration(days: index * 7));
      // focusedDate.value = newFocusedDate;
      update(['weekSelector', 'focusedDate']);
    }
    // DateTime newFocusedDate =
    //     startOfWeek(focusedDate.value).add(Duration(days: index * 7));
    // focusedDate.value = newFocusedDate;
    // update(['weekSelector', 'focusedDate']);
  }

  // Calculate the start of the week for a given date

  // Helper to check if two dates are the same day
  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
// }

// class Meeting {
//   final String time;
//   final String name;
//   final String profileImage;

//   Meeting({
//     required this.time,
//     required this.name,
//     required this.profileImage,
//   });
// }
}
