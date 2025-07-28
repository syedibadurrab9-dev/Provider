// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_appauth/flutter_appauth.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:jothidam/data/model/user_model.dart';
// import 'package:jothidam/data/model/login_model.dart';
// import 'package:jothidam/data/respository/account_setup_repo.dart';
// import 'package:jothidam/data/respository/auth_repo.dart';
// import 'package:jothidam/utilities/app_utilities.dart';
// import 'package:jothidam/utilities/customWidgets/customSnackbar.dart';
// import 'package:jothidam/utilities/debug.dart';
// import 'package:flutter/services.dart';
// import '../data/model/response/response_model.dart'; // Import MethodChannel
//
// class AuthController extends GetxController {
//   final RxInt start = 120.obs; // Observable timer for any time-bound functionality
//   RxBool isLoading = false.obs;
//   final FlutterAppAuth appAuth = const FlutterAppAuth();
//   List<TextEditingController> textEditingController =
//       List.generate(4, (index) => TextEditingController());
//   List<FocusNode> focusNodes = List.generate(4, (index) => FocusNode());
//   RxBool allFieldsFilled = false.obs; // Observable for field status
//   Timer? timer;
//   final AuthRepo _authRepo = Get.find();
//   final AccountSetupRepo _accountSetupRepo = Get.find();
//   LoginModel loginModel = LoginModel();
//   UserModel userModel = UserModel();
//   static const platform =
//       MethodChannel('com.aarudam.provider/deeplink'); // MethodChannel for deep link
//   // AuthTokenModel _authTokenModel = AuthTokenModel();
//   @override
//   void onInit() {
//     super.onInit();
//     startTimer();
//     initDeepLinkListener(); // Initialize the deep link listener
//   }
//
//   @override
//   void onClose() {
//     timer?.cancel();
//     super.onClose();
//   }
//
//   void startTimer() {
//     timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       if (start.value <= 0) {
//         timer?.cancel();
//       } else {
//         start.value--;
//       }
//     });
//   }
//
//   Future<void> initDeepLinkListener() async {
//     platform.setMethodCallHandler((call) async {
//       if (call.method == 'onDeepLink') {
//         final String? code = call.arguments;
//         if (code != null) {
//           debug('Deep Link Code: $code');
//           // Handle the deep link data here, e.g., navigate to a specific screen
//         }
//       }
//     });
//   }
//
//   bool areAllFieldsFilled(List<TextEditingController> controllers) {
//     for (var controller in controllers) {
//       if (controller.text.isEmpty) {
//         return false;
//       }
//     }
//     return true;
//   }
//
//   bool clearAllFields(List<TextEditingController> controllers) {
//     for (var controller in controllers) {
//       controller.clear();
//     }
//     return true;
//   }
//
//   Future<ResponseModel> getDataUser() async {
//     try {
//       Response response = await _authRepo.getUserData();
//       if (response.statusCode! >= 200 && response.statusCode! <= 300) {
//         // Check if resultData is a list and handle it appropriately
//         dynamic resultData = response.body['resultData'];
//
//         if (resultData is List && resultData.isNotEmpty) {
//           // Assuming you want to use the first item in the list
//           userModel = UserModel.fromJson(resultData[0]);
//         } else if (resultData is Map<String, dynamic>) {
//           userModel = UserModel.fromJson(resultData);
//         } else {
//           throw Exception("Unexpected data type for resultData: ${resultData.runtimeType}");
//         }
//         return ResponseModel(true, response.body.toString());
//       } else {
//         // Handle the error
//         isLoading.value = false; // Reset loading state on error
//         update(['SignInButton']);
//         return ResponseModel(false, response.body.toString());
//       }
//     } catch (e) {
//       debug('Exception: $e');
//       isLoading.value = false; // Reset loading state on error
//       update(['SignInButton']);
//       return ResponseModel(false, "Unexpected error occurred");
//     }
//   }
//
//   Future<ResponseModel> validateUser(BuildContext context) async {
//     try {
//       Response response = await _authRepo.validateUser();
//       debug('Response Body: ${response.body}');
//
//       if (response.statusCode! >= 200 && response.statusCode! <= 300) {
//         loginModel = LoginModel.fromJson(jsonDecode(jsonEncode(response.body['resultData'])));
//         debug("Login Model: $loginModel");
//         _authRepo.saveLoginData(loginModel);
//         return ResponseModel(true, response.body.toString());
//       } else {
//         debug('Error Status Text: ${response.statusText}');
//         isLoading.value = false; // Reset loading state on error
//         update(['SignInButton']);
//         // ApiChecker.checkApi(response, context);
//         return ResponseModel(false, response.body.toString());
//       }
//     } catch (e) {
//       debug('Exception: $e');
//       isLoading.value = false; // Reset loading state on error
//       update(['SignInButton']);
//       showCustomSnackBar(context: context, text: "Unexpected error occurred");
//       return ResponseModel(false, "Unexpected error occurred");
//     }
//   }
//
//   Future<void> deleteData() async {
//     await _authRepo.deleteLoginData();
//     await _authRepo.deleteTokenData();
//   }
//
//   Future<ResponseModel> signOutWithAzureB2C() async {
//     try {
//       // Retrieve the ID token from the authentication repository
//       final idToken = _authRepo.readTokenData();
//       if (idToken == null || idToken.isEmpty) {
//         return ResponseModel(false, "ID Token not found. Cannot log out.");
//       }
//
//       debug("ID Token: $idToken");
//
//       // Define the end session endpoint for Azure B2C logout
//       const endSessionEndpoint =
//           'https://jothidam.b2clogin.com/tfp/jothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/oauth2/v2.0/logout';
//
//       // Execute the end session request to sign the user out
//       final EndSessionResponse? endSessionResponse = await appAuth.endSession(
//         EndSessionRequest(
//           idTokenHint: idToken, // Required for B2C logout
//           postLogoutRedirectUrl: 'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D',
//           serviceConfiguration: const AuthorizationServiceConfiguration(
//             authorizationEndpoint:
//                 'https://jothidam.b2clogin.com/tfp/jothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/oauth2/v2.0/authorize',
//             tokenEndpoint:
//                 'https://jothidam.b2clogin.com/tfp/jothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/oauth2/v2.0/token',
//             endSessionEndpoint: endSessionEndpoint,
//           ),
//         ),
//       );
//
//       // Check if the session response is null or if the user canceled the flow
//       if (endSessionResponse == null) {
//         return ResponseModel(false, "Failed to logout. No response from the server.");
//       }
//
//       // If successful, clear local data related to the user
//
//       debug("Logout successful: ${endSessionResponse.state}");
//       return ResponseModel(true, "Successfully logged out");
//     } catch (e) {
//       debug("Error during Azure B2C logout: $e");
//       return ResponseModel(false, "Unexpected error occurred during logout: $e");
//     }
//   }
//
//   Future<void> signInWithAzureB2C(BuildContext context) async {
//     try {
//       isLoading.value = true;
//       update(['SignInButton']);
//
//       final AuthorizationTokenResponse? result = await appAuth.authorizeAndExchangeCode(
//         AuthorizationTokenRequest(
//           discoveryUrl:
//               'https://jothidam.b2clogin.com/sothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/v2.0/.well-known/openid-configuration',
//           '33b35a1b-0602-42ff-9c00-56410680bc7a',
//           // Your Azure AD B2C client ID
//           'msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D',
//           // Your Azure AD B2C redirect URI
//           serviceConfiguration: const AuthorizationServiceConfiguration(
//             authorizationEndpoint:
//                 'https://jothidam.b2clogin.com/tfp/jothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/oauth2/v2.0/authorize',
//             tokenEndpoint:
//                 'https://jothidam.b2clogin.com/tfp/jothidam.onmicrosoft.com/B2C_1_SignUp_SignIn_Policy/oauth2/v2.0/token',
//           ),
//           scopes: ['openid', 'profile', 'offline_access'], // Replace with your API's scope
//         ),
//       );
//
//       if (result != null) {
//         debug("result.idToken ${result.idToken}");
//         await _authRepo.saveTokenData(result.idToken ?? '').then(
//           (value) async {
//             final response = await validateUser(context); // Validate the user
//             if (response.isSuccess) {
//               String path;
//               await _accountSetupRepo.deleteUserData();
//               userModel = UserModel(); // Clear old user data
//               await getDataUser(); // Fetch user data
//               // Check if the user name exists
//               path = await determineUserNavigationPath(userModel);
//
//               isLoading.value = false; // Stop loading
//               context.go(path); // Navigate to the correct path
//             }
//           },
//         );
//       }
//
//       isLoading.value = false;
//     } catch (e) {
//       debug('Error: $e');
//       isLoading.value = false; // Reset loading state on error
//       update(['SignInButton']);
//       showCustomSnackBar(context: context, text: "Error during Azure B2C sign-in");
//     }
//   }
// }

//------------------------------------------------------------------------------------------------------------------------------------------------------
//------------------------------------------------------------------------------------------------------------------------------------------------------
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/auth/data/models/login_model.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/config/app_utilities.dart';

import '../../../../../core/helpers/api/api_checker.dart';
import '../../../../../core/helpers/response/response_model.dart'; // Import MethodChannel

class AuthController extends GetxController {
  final RxInt start =
      120.obs; // Observable timer for any time-bound functionality
  RxBool isLoading = false.obs;
  final FlutterAppAuth appAuth = const FlutterAppAuth();
  List<TextEditingController> textEditingController =
      List.generate(4, (index) => TextEditingController());
  List<FocusNode> focusNodes = List.generate(4, (index) => FocusNode());
  RxBool allFieldsFilled = false.obs; // Observable for field status
  Timer? timer;
  final AuthRepo _authRepo = Get.find();
  final AccountSetupRepo _accountSetupRepo = Get.find();
  LoginModel loginModel = LoginModel();
  UserModel userModel = UserModel();
  String clientID = "6b9f491d-95c3-4451-96f6-5ef576e6d372"; // Updated client ID
  String redirectUri =
      "msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D"; // Updated redirect URI
  static const platform = MethodChannel(
      'com.aarudam.provider/deeplink'); // MethodChannel for deep link
  // AuthTokenModel _authTokenModel = AuthTokenModel();

  @override
  void onInit() {
    super.onInit();
    // startTimer();
    initDeepLinkListener(); // Initialize the deep link listener
  }

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }

  // void startTimer() {
  //   timer = Timer.periodic(const Duration(seconds: 1), (_) {
  //     if (start.value <= 0) {
  //       timer?.cancel();
  //     } else {
  //       start.value--;
  //     }
  //   });
  // }

  Future<void> initDeepLinkListener() async {
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLink') {
        final String? code = call.arguments;
        if (code != null) {
          // debug('Deep Link Code: $code');
          // Handle the deep link data here, e.g., navigate to a specific screen
        }
      }
    });
  }

  Future<void> performAutoLogin(String token) async {
    await _authRepo.saveTokenData(token).then(
      (value) async {
        final response = await validateUser(); // Validate the user
        if (response.isSuccess) {
          final sc = Get.find<StorageController>();
          sc.saveId(loginModel.id ?? '');

          await determineUserNavigationPath(loginModel);

          // path = '/dashboard';

          isLoading.value = false; // Stop loading
          update(['SignInButton']);
          // Navigate to the correct path
        }
      },
    );
  }

  Future<String> exchangeCodeForTokens(String code) async {
    try {
      final response = await http.post(
        Uri.parse(
            'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/token'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'authorization_code',
          'client_id': clientID,
          'scope': 'openid profile offline_access',
          'code': code,
          'redirect_uri': redirectUri,
        },
      );

      if (response.statusCode == 200) {
        final String token = json.decode(response.body)['id_token'].toString();
        log('Token is: $token');
        Get.back(result: token);

        return token;
      } else {
        throw Exception('Token exchange failed: ${response.statusCode}');
      }
    } catch (e) {
      log('Error: $e');
      return '';
    }
  }

  // Future<void> performAutoLogin(String token) async {
  //   await _authRepo.saveTokenData(token).then(
  //     (value) async {
  //       final response = await validateUser(); // Validate the user
  //       if (response.isSuccess) {

  //         await determineUserNavigationPath();

  //         // path = '/dashboard';

  //         isLoading.value = false; // Stop loading
  //         update(['SignInButton']);
  //         // Navigate to the correct path
  //       }
  //     },
  //   );
  // }

  Future<void> signInWithInAppWebView(String url) async {
    String token = '';

    isLoading.value = true;
    update(['SignInButton']);

    log('Redirect URL: $url');
    Uri uri = Uri.parse(url);
    String? code = uri.queryParameters['code'];

    if (code != null) {
      log('Code received: $code');
      StorageController().saveAzureCode(code);
      token = await exchangeCodeForTokens(code);
      if (token.isNotEmpty) {
        await _authRepo.saveTokenData(token).then(
          (value) async {
            final response = await validateUser();

            if (response.isSuccess) {
              // debug("we are here in is Success");

              await determineUserNavigationPath(loginModel);

              isLoading.value = false;

              // LoginModel model = LoginModel();

              final sc = Get.find<StorageController>();
              sc.saveId(loginModel.id ?? '');
            }
          },
        );
      } else {
        Get.snackbar(
            'Error', 'Something went wrong on our side, please try again',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } else if (uri.queryParameters.containsKey('error')) {
      log('Error: ${uri.queryParameters['error_description']}');
    }
  }

  void updateSigninButton(bool showLoading) {
    isLoading.value = showLoading;
    update(['SignInButton']);
  }

  bool areAllFieldsFilled(List<TextEditingController> controllers) {
    for (var controller in controllers) {
      if (controller.text.isEmpty) {
        return false;
      }
    }
    return true;
  }

  bool clearAllFields(List<TextEditingController> controllers) {
    for (var controller in controllers) {
      controller.clear();
    }
    return true;
  }

  Future<ResponseModel> getDataUser() async {
    try {
      //HERE

      Response response = await _authRepo.getUserData();

      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        log('Here');
        log('here with res : ${response.body}');
        // Check if resultData is a list and handle it appropriately
        final Map<String, dynamic>? resultData =
            jsonDecode(response.body)['resultData'];
        if (jsonDecode(response.body)['status'] != null &&
            jsonDecode(response.body)['status'] == 404) {
          return ResponseModel(false, 'No data found');
        } else {
          userModel = UserModel.fromJson(resultData ?? {});
          _accountSetupRepo.saveUserData(userModel);
        }

        return ResponseModel(true, response.body.toString());
      } else {
        // Handle the error
        isLoading.value = false; // Reset loading state on error
        update(['SignInButton']);
        return ResponseModel(false, response.body.toString());
      }
    } catch (e) {
      log('$e');

      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      // debug('Exception: $e');
      isLoading.value = false; // Reset loading state on error
      update(['SignInButton']);
      return ResponseModel(false, "Unexpected error occurred");
    }
  }

  Future<ResponseModel> validateUser() async {
    try {
      dynamic response = await _authRepo.validateUser();
      // debug('Response Body: ${response.body}');

      final Map<String, dynamic> extractedResponse = jsonDecode(response.body);
      log('http validate user response : ${jsonDecode(response.body)}');
      log('extractedId ${extractedResponse['resultData']}');

      String extractedUserId = extractedResponse['resultData']['id'] ?? '';

      //saving user id to storage if not present previously
      String storedId = StorageController().getStoredId();
      if (storedId == '' && extractedUserId != '') {
        StorageController().saveId(extractedUserId);
      }

      if (response.statusCode! >= 200 && response.statusCode! <= 300) {
        loginModel =
            LoginModel.fromJson(jsonDecode(response.body)['resultData']);
        log('here with loginModel ${loginModel.toJson()}');

        // loginModel = LoginModel.fromJson(
        //     jsonDecode(jsonEncode(response.body['resultData'])));

        // debug("Login Model: $loginModel");
        _authRepo.saveLoginData(loginModel); //saving login data in storage
        StorageController().setProviderStatus(loginModel.status);

        return ResponseModel(true, response.body.toString());
      } else {
        // debug('Error Status Text: ${response.statusText}');
        isLoading.value = false; // Reset loading state on error
        update(['SignInButton']);
        ApiChecker.checkApi(response);
        return ResponseModel(false, response.body.toString());
      }
    } catch (e) {
      log('$e');

      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      // debug('Exception: $e');
      isLoading.value = false; // Reset loading state on error
      update(['SignInButton']);

      return ResponseModel(false, "Unexpected error occurred");
    }
  }

  Future<ResponseModel> signOutWithAzureB2C() async {
    try {
      final idToken = _authRepo.readTokenData();

      if (idToken == null || idToken.isEmpty) {
        return ResponseModel(false, "ID Token not found. Cannot log out.");
      }

      const endSessionEndpoint =
          'https://sothidamad.b2clogin.com/tfp/sothidamad.onmicrosoft.com/B2C_1_provider_signin_policy/oauth2/v2.0/logout';

      final EndSessionResponse? endSessionResponse = await appAuth.endSession(
        EndSessionRequest(
          idTokenHint: idToken,
          postLogoutRedirectUrl: redirectUri,
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint:
                'https://sothidamad.b2clogin.com/tfp/sothidamad.onmicrosoft.com/B2C_1_provider_signin_policy/oauth2/v2.0/authorize',
            tokenEndpoint:
                'https://sothidamad.b2clogin.com/tfp/sothidamad.onmicrosoft.com/B2C_1_provider_signin_policy/oauth2/v2.0/token',
            endSessionEndpoint: endSessionEndpoint,
          ),
        ),
      );
      if (endSessionResponse == null) {
        return ResponseModel(
            false, "Failed to logout. No response from the server.");
      }

      // debug("Logout successful: ${endSessionResponse.state}");
      return ResponseModel(true, "Successfully logged out");
    } on PlatformException {
      return ResponseModel(true, "Platform exception but trying to logout:");
    } catch (e) {
      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      return ResponseModel(
          false, "Unexpected error occurred during logout: $e");
    }
  }

  Future<void> signInWithAzureB2C(BuildContext context,
      {String? domainHint = ''}) async {
    String endPoint = '';
    try {
      isLoading.value = true;

      update(['SignInButton']);

      if (domainHint != '') {
        endPoint =
            'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize?domain_hint=$domainHint';
        Get.back();
      } else {
        endPoint =
            'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/authorize';
      }

      final AuthorizationTokenResponse? result =
          await appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          discoveryUrl:
              'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/.well-known/openid-configuration',
          clientID,
          redirectUri,
          serviceConfiguration: AuthorizationServiceConfiguration(
            authorizationEndpoint: endPoint,
            tokenEndpoint:
                'https://AarudamIndia.b2clogin.com/tfp/AarudamIndia.onmicrosoft.com/B2C_1_provider_sisu_policy/oauth2/v2.0/token',
          ),
          scopes: ['openid', 'profile', 'offline_access'],
        ),
      );

      Get.back();

      if (result != null) {
        await _authRepo.saveTokenData(result.idToken ?? '').then(
          (value) async {
            final response = await validateUser();

            if (response.isSuccess) {
              // debug("we are here in is Success");
              final sc = Get.find<StorageController>();
              sc.saveId(loginModel.id ?? '');

              await determineUserNavigationPath(loginModel);

              isLoading.value = false;

              // LoginModel model = LoginModel();
            }
          },
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false; // Reset loading state on error
      update(['SignInButton']);
      Get.snackbar('Something went wrong',
          'Your request cannot be completed at this time. Please try again later.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      isLoading.value = false;
      update(['SignInButton']);
    }
  }
}
