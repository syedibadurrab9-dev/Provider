// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
//
// class Availability {
//   String day;
//   bool isAvailable;
//   List<TimeSlot> timeSlots;
//
//   Availability({
//     required this.day,
//     this.isAvailable = false,
//     this.timeSlots = const [],
//   });
//
//   factory Availability.fromJson(Map<String, dynamic> json) {
//     return Availability(
//       day: json['day'],
//       isAvailable: json['isAvailable'],
//       timeSlots: (json['timeSlots'] as List).map((slot) => TimeSlot.fromJson(slot)).toList(),
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'day': day,
//       'isAvailable': isAvailable,
//       'timeSlots': timeSlots.map((slot) => slot.toJson()).toList(),
//     };
//   }
//
//   @override
//   String toString() {
//     return 'Availability(day: $day, isAvailable: $isAvailable, timeSlots: $timeSlots)';
//   }
// }
//
// class TimeSlot {
//   TimeOfDay start;
//   TimeOfDay end;
//
//   TimeSlot(this.start, this.end);
//
//   factory TimeSlot.fromJson(Map<String, dynamic> json) {
//     return TimeSlot(
//       TimeOfDay(hour: json['startHour'], minute: json['startMinute']),
//       TimeOfDay(hour: json['endHour'], minute: json['endMinute']),
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'startHour': start.hour,
//       'startMinute': start.minute,
//       'endHour': end.hour,
//       'endMinute': end.minute,
//     };
//   }
//
//   @override
//   String toString() {
//     return 'TimeSlot(start: ${_formatTimeOfDay(start)}, end: ${_formatTimeOfDay(end)})';
//   }
//
//   String _formatTimeOfDay(TimeOfDay time) {
//     final now = DateTime.now();
//     final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
//     final format = DateFormat('HH:mm'); // 24-hour format
//     return format.format(dt);
//   }
// }
