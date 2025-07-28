import 'package:jothidam/app/features/meetings/data/model/time_slots.dart';

class Availabilities {
  String? id;
  String? dayOfWeek;
  bool? isAvailable;
  List<TimeSlots>? timeSlots;
  String? providerId;

  Availabilities(
      {this.id,
      this.dayOfWeek,
      this.isAvailable,
      this.timeSlots,
      this.providerId});

  Availabilities.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dayOfWeek = json['dayOfWeek'];
    isAvailable = json['isAvailable'];
    if (json['timeSlots'] != null) {
      timeSlots = <TimeSlots>[];
      json['timeSlots'].forEach((v) {
        timeSlots!.add(TimeSlots.fromJson(v));
      });
    }
    providerId = json['providerId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['dayOfWeek'] = dayOfWeek;
    data['isAvailable'] = isAvailable;
    if (timeSlots != null) {
      data['timeSlots'] = timeSlots!.map((v) => v.toJson()).toList();
    }
    data['providerId'] = providerId;
    return data;
  }

  @override
  String toString() {
    return 'Availabilities{id: $id, dayOfWeek: $dayOfWeek, isAvailable: $isAvailable, timeSlots: $timeSlots}';
  }
}
