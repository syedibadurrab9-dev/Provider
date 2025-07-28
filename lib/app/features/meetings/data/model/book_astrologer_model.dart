import 'package:jothidam/app/features/meetings/data/model/availabilities.dart';

class BookAstrologerModel {
  int? status;
  String? message;
  List<Availabilities>? resultData; // Changed from ResultData to Availabilities
  bool? success;

  BookAstrologerModel(
      {this.status, this.message, this.resultData, this.success});

  BookAstrologerModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['resultData'] != null) {
      resultData = <Availabilities>[];
      json['resultData'].forEach((v) {
        resultData!.add(Availabilities.fromJson(v));
      });
    }
    success = json['success'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (resultData != null) {
      data['resultData'] = resultData!.map((v) => v.toJson()).toList();
    }
    data['success'] = success;
    return data;
  }
}
