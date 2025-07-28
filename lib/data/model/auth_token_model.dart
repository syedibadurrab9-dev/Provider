// class AuthTokenModel {
//   String? idToken;
//   String? refreshToken;
//   String? tokenType;
//   String? additionalParameters;
//   List<String>? scopes;
//   String role; // Added role property
//
//   AuthTokenModel({
//     this.idToken,
//     this.refreshToken,
//     this.tokenType,
//     this.additionalParameters,
//     this.scopes,
//     this.role = 'provider', // Set default role to 'consumer'
//   });
//
//   // Factory constructor to create an instance from a JSON map
//   factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
//     return AuthTokenModel(
//       idToken: json['idToken'] as String?,
//       refreshToken: json['refreshToken'] as String?,
//       tokenType: json['tokenType'] as String?,
//       additionalParameters: json['additionalParameters'] as String?,
//       scopes: List<String>.from(json['scopes'] ?? []),
//       role: json['role'] as String? ?? 'provider', // Set default role to 'consumer' if not provided
//     );
//   }
//
//   // Method to convert an instance to a JSON map
//   Map<String, dynamic> toJson() {
//     return {
//       'idToken': idToken,
//       'refreshToken': refreshToken,
//       'tokenType': tokenType,
//       'additionalParameters': additionalParameters,
//       'scopes': scopes,
//       'role': role, // Include role in the JSON map
//     };
//   }
// }
