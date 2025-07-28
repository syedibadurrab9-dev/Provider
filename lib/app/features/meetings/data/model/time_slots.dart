class TimeSlots {
  String? id;
  String? startHour;
  String? startMinute;
  String? endHour;
  String? endMinute;
  String? providerAvailabilityId;

  TimeSlots(
      {this.id,
      this.startHour,
      this.startMinute,
      this.endHour,
      this.endMinute,
      this.providerAvailabilityId});

  TimeSlots.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    startHour = json['startHour'];
    startMinute = json['startMinute'];
    endHour = json['endHour'];
    endMinute = json['endMinute'];
    providerAvailabilityId = json['providerAvailabilityId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['startHour'] = startHour;
    data['startMinute'] = startMinute;
    data['endHour'] = endHour;
    data['endMinute'] = endMinute;
    data['providerAvailabilityId'] = providerAvailabilityId;
    return data;
  }

  @override
  String toString() {
    return 'TimeSlots{id: $id, startHour: $startHour, startMinute: $startMinute, endHour: $endHour, endMinute: $endMinute}';
  }
}
