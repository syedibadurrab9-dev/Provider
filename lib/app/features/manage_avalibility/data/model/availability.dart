import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';

class Availability {
  String? availabilityId;
  String dayOfWeek;

  bool isAvailable;
  List<TimeSlot> timeSlots;

  Availability({
    this.availabilityId,
    required this.dayOfWeek,
    this.isAvailable = false,
    this.timeSlots = const [],
  });

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      availabilityId: json['id'],
      dayOfWeek: json['dayOfWeek'],
      isAvailable: json['isAvailable'],
      timeSlots: (json['timeSlots'] as List)
          .map((slot) => TimeSlot.fromJson(slot))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availabilityId': availabilityId,
      'dayOfWeek': dayOfWeek,
      'isAvailable': isAvailable,
      'timeSlots': timeSlots.map((slot) => slot.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'Availability(\n'
        '  availabilityId: $availabilityId, \n'
        '  dayOfWeek: $dayOfWeek,\n'
        '  isAvailable: $isAvailable,\n'
        '  timeSlots: $timeSlots,\n'
        ')';
  }
}
