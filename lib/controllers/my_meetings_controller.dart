import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MyMeetingsController extends GetxController {
  // Date variables
  var selectedDate = DateTime.now().obs;
  var focusedDate = DateTime.now().obs;
  var pageController = PageController().obs;
  var isAvailable = true.obs;
  // Meeting data for each date
  var meetings = <String, List<Meeting>>{}.obs;

  // Initialize and fetch meetings for the current date

  @override
  void onInit() {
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
    getMeetingsForDate(selectedDate.value);
    super.onInit();
  }

  void toggleAvailability(bool value) {
    isAvailable.value = value;
    update(['availabilitySwitch']);
  }

  int calculateWeekIndex(DateTime date) {
    DateTime firstDayOfTheYear = DateTime(date.year, 1, 1);
    int daysDifference = date.difference(firstDayOfTheYear).inDays;
    return (daysDifference ~/ 7); // Calculate the week index
  }

  // Fetch meetings for a specific date
  void getMeetingsForDate(DateTime date) {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);

    // Reset the meetings for the current date to avoid duplicates
    meetings[dateKey] = []; // Clear previous data for that date

    // Add meetings for the new date
    meetings[dateKey]?.addAll([
      Meeting(
        time: '09:00 AM - 10:00 AM',
        name: 'Vibhore Shah',
        profileImage: 'assets/vibhore.jpg',
      ),
      Meeting(
        time: '10:30 AM - 11:00 AM',
        name: 'Saanvi Banerjee',
        profileImage: 'assets/saanvi.jpg',
      ),
    ]);

    // Debug print
    print('Meetings for $dateKey: ${meetings[dateKey]}');

    // Notify listeners to update UI
    update(['meetings']);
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
    selectedDate.value = date;
    focusedDate.value = date; // Update focusedDate as well to refresh the top bar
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
    DateTime newFocusedDate = startOfWeek(focusedDate.value).add(Duration(days: index * 7));
    focusedDate.value = newFocusedDate;
    update(['weekSelector', 'focusedDate']);
  }

  // Calculate the start of the week for a given date

  // Helper to check if two dates are the same day
  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}

class Meeting {
  final String time;
  final String name;
  final String profileImage;

  Meeting({
    required this.time,
    required this.name,
    required this.profileImage,
  });
}
