class ErrorResponse {
  List<Errors> errors;

  ErrorResponse({required this.errors});

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      errors: List<Errors>.from(json["errors"].map((x) => Errors.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "errors": List<dynamic>.from(errors.map((x) => x.toJson())),
    };
  }
}

class Errors {
  String code;
  String message;

  Errors({required this.code, required this.message});

  factory Errors.fromJson(Map<String, dynamic> json) {
    return Errors(
      code: json["code"],
      message: json["message"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "code": code,
      "message": message,
    };
  }
}
