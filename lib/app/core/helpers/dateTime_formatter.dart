class DatetimeFormatter {
  static String formatTime(String time) {
    if (time.length == 1) {
      time = '0$time';
    }
    return time;
  }

  static String getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour >= 3 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Afternoon';
    return 'Evening';
  }

  static String checkAmPm(int hour24) {
    if (hour24 == 24) {
      return 'AM';
    }
    return hour24 > 12 ? 'PM' : 'AM';
  }

  static String convertHourToAmPm(int hour24) {
    // Determine if it's AM or PM

    // Convert hour to 12-hour format
    int hour12 = hour24 % 12;
    if (hour12 == 0) {
      hour12 = 12; // 12-hour clock should use 12 instead of 0
    }

    // Return the formatted string
    return '$hour12';
  }

  static String getDay(int day) {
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

  static String getMonthName(int month) {
    final months = {
      1: 'January',
      2: 'February',
      3: 'March',
      4: 'April',
      5: 'May',
      6: 'June',
      7: 'July',
      8: 'August',
      9: 'September',
      10: 'October',
      11: 'November',
      12: 'December'
    };

    return months[month] ?? 'Invalid Month';
  }
}
