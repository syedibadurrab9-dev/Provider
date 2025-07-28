class CustomDatetime {
  final DateTime date;
  final String startHour;
  final String startMinute;
  final String endHour;
  final String endMinute;

  CustomDatetime({
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
  });

  factory CustomDatetime.fromJson(Map<String, dynamic> json) {
    return CustomDatetime(
      date: DateTime.parse(json['date']),
      startHour: json['startHour'],
      startMinute: json['startMinute'],
      endHour: json['endHour'],
      endMinute: json['endMinute'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
    };
  }
}
