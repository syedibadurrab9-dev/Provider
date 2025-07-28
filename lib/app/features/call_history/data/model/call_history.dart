import 'dart:convert';

import 'package:jothidam/app/features/call_history/data/model/feedback.dart';
import 'package:jothidam/app/features/doc_upload/model/call_doc.dart';

class CallHistory {
  String? consumerId;
  String? consumerName;
  String? duration;
  String? callDateTime;
  String? profilePictureUrl;
  String? callType;
  List? attachments;
  CallFeedback? feedback;
  List<CallDoc> files;

  // Constructor
  CallHistory(
      {this.consumerId = '',
      this.consumerName = '',
      this.duration = '',
      this.callDateTime = '',
      this.profilePictureUrl = '',
      this.callType = '',
      this.attachments = const [],
      this.feedback,
      this.files = const []});

  // Convert a CallHistory object into a JSON map
  Map<String, dynamic> toJson() {
    return {
      'consumerId': consumerId,
      'consumerName': consumerName,
      'duration': duration,
      'callDateTime': callDateTime,
      'profilePictureUrl': profilePictureUrl,
      'callType': callType,
      'attachments': attachments,
      'feedBack': feedback,
      'files': files.map((file) => file.toJson()).toList(),
    };
  }

  // Convert a JSON map into a CallHistory object
  factory CallHistory.fromJson(Map<String, dynamic> json) {
    return CallHistory(
      consumerId: json['consumerId'] ?? '',
      consumerName: json['consumerName'] ?? '',
      duration: json['duration'] ?? '',
      callDateTime: json['callDateTime'] ?? '',
      profilePictureUrl: json['profilePictureUrl'] ?? '',
      callType: json['callType'] ?? 'audio',
      attachments:
          json['attachments'] != null ? List.from(json['attachments']) : [],
      feedback: json['feedBack'] != null
          ? CallFeedback.fromJson(json['feedBack'])
          : null,
      files: (json['files'] as List?)
              ?.map((file) => CallDoc.fromJson(file))
              .toList() ??
          [],
    );
  }
  @override
  String toString() {
    return 'CallHistory(consumerId: $consumerId, consumerName: $consumerName, duration: $duration, callDateTime: $callDateTime, profilePictureUrl: $profilePictureUrl, callType: $callType, attachments: $attachments)';
  }
}
