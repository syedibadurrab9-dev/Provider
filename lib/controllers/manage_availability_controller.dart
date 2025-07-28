import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/controllers/account_setup_controller.dart';
import 'package:jothidam/controllers/dashboard_controller.dart';
import 'package:jothidam/controllers/setup_account_controller_2.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/debug.dart';
import 'package:table_calendar/table_calendar.dart';

import '../data/api/api_checker.dart';
import '../data/model/response/response_model.dart';
import '../data/model/user_model.dart';
import '../data/respository/account_setup_repo.dart';
import '../utilities/customWidgets/customSnackbar.dart';
import 'auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/model/availability_model.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/model/user_model.dart';

class ManageAvailabilityController extends GetxController {
  // Observables for date management
  Rx<DateTime> selectedDate = DateTime.now().obs;
  Rx<DateTime> focusedDate = DateTime.now().obs;
  Rx<DateTime> firstDay = DateTime.now().obs;
  Rx<DateTime> lastDay = DateTime(2030).obs;
  Rx<PageController> pageController = PageController().obs;
  bool isLoading = false;
  final AccountSetupRepo _accountSetupRepo = Get.find();
  RxList<Availability> availabilityList = [
    Availability(dayOfWeek: 'Sun'),
    Availability(dayOfWeek: 'Mon'),
    Availability(dayOfWeek: 'Tue'),
    Availability(dayOfWeek: 'Wed'),
    Availability(dayOfWeek: 'Thu'),
    Availability(dayOfWeek: 'Fri'),
    Availability(dayOfWeek: 'Sat'),
  ].obs;
  UserModel userModel = UserModel();
  DashboardController cont = Get.find();
  @override
  void onInit() {
    super.onInit();
    pageController.value = PageController(initialPage: _calculateWeekIndex(focusedDate.value));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      jumpToWeek(_calculateWeekIndex(focusedDate.value));
    });
    // Load the user's availability for upcoming weeks
  }

  void getData() async {
    userModel = cont.userModel;
    _initializeAvailabilityForUpcomingWeeks();
  }

  // Date & Week handling methods
  DateTime startOfWeek(DateTime date) {
    int daysToSubtract = date.weekday % 7;
    return date.subtract(Duration(days: daysToSubtract));
  }

  int _calculateWeekIndex(DateTime date) {
    DateTime firstDayOfFirstWeek = startOfWeek(firstDay.value);
    return date.difference(firstDayOfFirstWeek).inDays ~/ 7;
  }

  void jumpToWeek(int index) {
    focusedDate.value = startOfWeek(firstDay.value).add(Duration(days: index * 7));
    update(['focusedDate']); // Update only the focused date UI part
  }

  void selectDate(DateTime day) {
    selectedDate.value = day;
    pageController.value.jumpToPage(_calculateWeekIndex(day));
    update(['AvailabilityDayCard']); // Update only the weekly view UI part
  }

  // Initialize availability based on user model

  void _initializeAvailabilityForUpcomingWeeks() {
    if (userModel.availabilities != null && userModel.availabilities!.isNotEmpty) {
      availabilityList.value = userModel.availabilities!;
      update(['AvailabilityList']); // Update the availability list UI part
    }
  }

  List<TimeSlot>? getTimeSlotsForDay(String dayOfWeek) {
    return availabilityList
        .firstWhereOrNull((availability) => availability.dayOfWeek == dayOfWeek)
        ?.timeSlots;
  }

  bool isDayAvailable(String dayOfWeek) {
    return availabilityList
            .firstWhereOrNull((availability) => availability.dayOfWeek == dayOfWeek)
            ?.isAvailable ??
        false;
  }

  // Show calendar method
  void showFullScreenCalendar(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Select Date',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                color: Colors.white,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: const Text(
                        'Select a Date',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: TableCalendar(
                        firstDay: DateTime(2020),
                        lastDay: DateTime(2030),
                        focusedDay: focusedDate.value,
                        availableCalendarFormats: {CalendarFormat.month: 'Month'},
                        headerStyle: HeaderStyle(titleCentered: true),
                        selectedDayPredicate: (day) => isSameDay(day, selectedDate.value),
                        enabledDayPredicate: (day) => day.isAfter(DateTime.now()),
                        onDaySelected: (selectedDay, focusedDay) {
                          selectDate(selectedDay);
                          focusedDate.value = focusedDay;
                          Navigator.pop(context);
                        },
                        calendarFormat: CalendarFormat.month,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(anim1),
          child: child,
        );
      },
    );
  }

  // Time Slot Handling
  bool isTimeSlotValid(String day, TimeOfDay start, TimeOfDay end) {
    int index = availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1) {
      var availability = availabilityList[index];
      // Start and end time validation (check if difference is at least 1 hour)
      if (start.hour + 1 != end.hour || start.minute != end.minute) {
        return false;
      }
      if (end.hour < start.hour || (end.hour == start.hour && end.minute <= start.minute)) {
        return false;
      }
      // Check for conflicts with existing time slots
      for (var slot in availability.timeSlots) {
        if ((start.hour < int.parse(slot.endHour) ||
                (start.hour == int.parse(slot.endHour) &&
                    start.minute < int.parse(slot.endMinute))) &&
            (end.hour > int.parse(slot.startHour) ||
                (end.hour == int.parse(slot.startHour) &&
                    end.minute > int.parse(slot.startMinute)))) {
          return false;
        }
      }
    }
    return true;
  }

  // Add a new time slot to a specific day
  void addTimeSlot(String day, TimeOfDay start, TimeOfDay end) {
    int index = availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1 && isTimeSlotValid(day, start, end)) {
      var availability = availabilityList[index];
      var updatedSlots = List<TimeSlot>.from(availability.timeSlots);

      updatedSlots.add(TimeSlot(
        startHour: start.hour.toString(),
        startMinute: start.minute.toString(),
        endHour: end.hour.toString(),
        endMinute: end.minute.toString(),
      ));

      availability.timeSlots = updatedSlots;
      availability.isAvailable = true; // Make sure the day is marked as available
      availabilityList[index] = availability;
      update(['AvailabilityDayCard']); // Ensure that this part updates the correct ID
    }
  }

  // Remove a time slot from a specific day
  void removeTimeSlot(String day, int index) {
    int dayIndex = availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (dayIndex != -1) {
      var availability = availabilityList[dayIndex];
      var updatedSlots = List<TimeSlot>.from(availability.timeSlots);
      updatedSlots.removeAt(index);
      availability.timeSlots = updatedSlots;
      // If no more time slots, mark day as unavailable
      if (updatedSlots.isEmpty) {
        availability.isAvailable = false;
      }
      availabilityList[dayIndex] = availability;
      update(['AvailabilityDayCard']); // Update the UI
    }
  }

  // Toggle day availability
  void toggleDayAvailability(String day) {
    int index = availabilityList.indexWhere((element) => element.dayOfWeek == day);
    if (index != -1) {
      var availability = availabilityList[index];
      availability.isAvailable = !availability.isAvailable;
      if (!availability.isAvailable) {
        availability.timeSlots.clear(); // Clear all time slots if day is not available
      }
      availabilityList[index] = availability;
      update(['AvailabilityDayCard']); // Update the UI
    }
  }

  Future<ResponseModel> saveAvailability(BuildContext context, UserModel userModelIn) async {
    debug(userModelIn);
    try {
      isLoading = true;
      update(['saveButton']);
      Response response = await _accountSetupRepo.reAddAccountDetail(userModelIn);
      ResponseModel responseModel;
      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        responseModel = ResponseModel(true, response.body.toString());
        showCustomSnackBar(
            context: context,
            text: "Updated Successfully",
            duration: const Duration(seconds: 2),
            backgroundColor: AppColors.kGreen);
        cont.userModel = userModelIn;
      } else {
        ApiChecker.checkApi(response, context);
        responseModel = ResponseModel(false, response.body["title"].toString());
      }
      isLoading = false;
      update(['saveButton']);
      return responseModel;
    } catch (e) {
      isLoading = false;
      update(['saveButton']);
      return ResponseModel(false, "Un-expected error occurred");
    }
  }

  // Save availability (could be adapted for API or persistence logic)
}
