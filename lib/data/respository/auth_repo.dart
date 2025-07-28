import 'dart:convert';

import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jothidam/data/model/login_model.dart';

import '../../utilities/AppConstants.dart';
import '../../utilities/debug.dart';
import '../api/api_client.dart';
import '../model/auth_token_model.dart';

class AuthRepo {
  final ApiClient apiClient;
  final GetStorage storage;

  AuthRepo({required this.apiClient, required this.storage});
  Future<void> saveTokenData(String tokenData) async {
    await storage.write(LocalConstants.TokenData, tokenData);
  }

  String? readTokenData() {
    return storage.read(LocalConstants.TokenData);
  }

  Future<Response> getUserData() async {
    return await apiClient.getData(
        "${ApiConstants.BASE_URL2}${ApiConstants.GetPROVIDER}${await readEmail()}",
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
          // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}'
        });
  }

  Future<Response> validateUser() async {
    String fcmToken = storage.read(LocalConstants.Fcm_Token) ?? '';
    debug("fcmToken fcmToken $fcmToken");
    return await apiClient
        .postData("${ApiConstants.BASE_URL}${ApiConstants.Validate}", {}, headers: {
      'Content-Type': 'application/json; charset=UTF-8',
      'role': 'provider',
      'DeviceToken': fcmToken,

      // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
      'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}'
    });
  }

  Future<void> deleteTokenData() async {
    await storage.remove(LocalConstants.TokenData);
  }

  bool checkHasData(String value) {
    final data = storage.read(value);
    return data != null; // Return true if data exists, false otherwise
  }

  Future<LoginModel> readLoginModel() async {
    try {
      if (checkHasData(LocalConstants.LoginModel)) {
        final login = await storage.read(LocalConstants.LoginModel);
        return LoginModel.fromJson(jsonDecode(login));
      } else {
        return LoginModel();
      }
    } catch (e) {
      debug(e);
      return LoginModel();
    }
  }

  Future<void> saveLoginData(var loginModel) async {
    await storage.write(LocalConstants.LoginModel, jsonEncode(loginModel));
  }

  Future<void> deleteLoginData() async {
    await storage.remove(LocalConstants.LoginModel);
  }

  Future<String> readEmail() async {
    try {
      if (checkHasData(LocalConstants.LoginModel)) {
        final loginModel = await storage.read(LocalConstants.LoginModel);
        LoginModel authTokenModel = LoginModel.fromJson(jsonDecode(loginModel));
        return authTokenModel.email ?? '';
      } else {
        return '';
      }
    } catch (e) {
      debug(e);
      return '';
    }
  }
}
