class LoginModel {
  String? id;
  String? userName;
  String? email;
  String? token;
  bool? isFirstOnBoardingCompleted;
  bool? isSecondOnBoardingCompleted;
  String? status; // Added status field

  LoginModel({
    this.id,
    this.userName,
    this.email,
    this.token,
    this.isFirstOnBoardingCompleted,
    this.isSecondOnBoardingCompleted,
    this.status, // Initialize status
  });

  // Factory constructor to create a LoginModel from JSON
  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      id: json['id'] as String?,
      userName: json['userName'] as String?,
      email: json['email'] as String?,
      token: json.containsKey('token') ? json['token'] as String? : null,
      isFirstOnBoardingCompleted: json['isFirstOnBoardingCompleted'] as bool?,
      isSecondOnBoardingCompleted: json['isSecondOnBoardingCompleted'] as bool?,
      status: json['status'] as String?, // Parse status
    );
  }

  // Method to convert LoginModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'email': email,
      'token': token,
      'isFirstOnBoardingCompleted': isFirstOnBoardingCompleted,
      'isSecondOnBoardingCompleted': isSecondOnBoardingCompleted,
      'status': status, // Add status to JSON
    };
  }

  @override
  String toString() {
    return 'LoginModel{id: $id, userName: $userName, email: $email, token: $token, '
        'isFirstOnBoardingCompleted: $isFirstOnBoardingCompleted, '
        'isSecondOnBoardingCompleted: $isSecondOnBoardingCompleted, '
        'status: $status}'; // Add status to toString
  }
}
