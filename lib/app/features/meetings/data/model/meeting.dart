class Meeting {
  String? id;
  String? appointmentDate;
  String? start;
  String? end;
  String? status;
  String? duration;
  String? consumerName;
  String? consumerPictureUrl;
  String? providerName;
  String? providerId;
  bool? isVideo;

  Meeting(
      {this.id,
      this.appointmentDate,
      this.start,
      this.end,
      this.status,
      this.duration,
      this.isVideo,
      this.consumerName,
      this.consumerPictureUrl,
      this.providerId,
      this.providerName});

  // fromJson constructor
  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] as String?,
      appointmentDate: json['appointmentDate'] as String?,
      start: json['start'] as String?,
      end: json['end'] as String?,
      status: json['status'] as String?,
      duration: json['duration'] as String?,
      consumerName: json['consumerName'] as String?,
      consumerPictureUrl: json['profilePicture'] as String?,
      isVideo: json['isVideo'] as bool?,
    );
  }

  // toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointmentDate': appointmentDate,
      'start': start,
      'end': end,
      'status': status,
      'duration': duration,
      'consumerName': consumerName,
      'consumerPictureUrl': consumerPictureUrl,
      'isVideo': isVideo
    };
  }
}
