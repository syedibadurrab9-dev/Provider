import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jothidam/app/config/cache/auth/data/models/login_model.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';

import '../../../../AppConstants.dart';
import '../../../../../core/helpers/api/api_client.dart';

class AuthRepo {
  final ApiClient apiClient;
  final GetStorage storage;

  AuthRepo({required this.apiClient, required this.storage});

  Future<void> saveTokenData(String tokenData) async {
    await storage.write(LocalConstants.TokenData, tokenData);
    await StorageController().saveToken(tokenData);
  }

  String? readTokenData() {
    return storage.read(LocalConstants.TokenData);
  }

  Future<Response> getUserData() async {
    return await apiClient.getData(
        "${ApiConstants.baseUrl}${ApiConstants.GetPROVIDER}${await readEmail()}",
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
          // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}'
        });
  }

  Future<dynamic> validateUser() async {
    String fcmToken = await FirebaseMessaging.instance.getToken() ?? '';
    // debug("fcmToken fcmToken $fcmToken");
    log("response : ${jsonEncode({
          'Content-Type': 'application/json; charset=UTF-8',
          'Role': 'Provider',

          'DeviceToken': fcmToken,

          // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
          'Authorization':
              'Bearer ${await storage.read(LocalConstants.TokenData)}'
        })}");
    final httpResponse = await http.post(
        Uri.parse("${ApiConstants.baseUrl}${ApiConstants.Validate}"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Role': 'Provider',
          'DeviceToken': fcmToken,
          'Authorization':
              'Bearer ${await storage.read(LocalConstants.TokenData)}'
        });

    return httpResponse;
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
      // TODO: handle error if needed
      // debug(e);
      return LoginModel();
    }
  }

  Future<void> saveLoginData(LoginModel loginModel) async {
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
      // debug(e);
      return '';
    }
  }
}
