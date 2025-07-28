class CalendarDate {
  int date;
  String month;
  int year;
  DateTime dateTime;
  bool? isLastDayOfMonth;
  String day;

  CalendarDate({
    required this.date,
    required this.month,
    required this.year,
    required this.dateTime,
    this.isLastDayOfMonth,
    required this.day,
  });

  factory CalendarDate.fromJson(Map<String, dynamic> json) {
    return CalendarDate(
      date: json['date'],
      month: json['month'],
      year: json['year'],
      dateTime: DateTime.parse(json['dateTime']),
      isLastDayOfMonth: json['isLastDayOfMonth'],
      day: json['day'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'month': month,
      'year': year,
      'dateTime': dateTime.toIso8601String(),
      'isLastDayOfMonth': isLastDayOfMonth,
      'day': day,
    };
  }
}
