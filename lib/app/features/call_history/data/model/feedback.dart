class CallFeedback {
  String? callId;
  int? communicationLevel;
  int? qualityOfService;
  int? valueOfService;
  String? description;
  bool? isProvider;

  CallFeedback({
    this.callId,
    this.communicationLevel,
    this.qualityOfService,
    this.valueOfService,
    this.description,
    this.isProvider = true,
  });

  factory CallFeedback.fromJson(Map<String, dynamic> json) {
    return CallFeedback(
      callId: json['callId'] as String?,
      communicationLevel: json['communicationLevel'] as int?,
      qualityOfService: json['qualityOfService'] as int?,
      valueOfService: json['valueOfService'] as int?,
      description: json['description'] as String?,
      isProvider: json['isProvider'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'callId': callId,
      'communicationLevel': communicationLevel,
      'qualityOfService': qualityOfService,
      'valueOfService': valueOfService,
      'description': description,
      'isProvider': isProvider,
    };
  }
}
