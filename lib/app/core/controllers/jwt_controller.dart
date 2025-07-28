import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:http/http.dart' as http;

class JWTController extends GetxController {
  @override
  void onInit() async {
    // TODO: implement onInit
    super.onInit();
    final String? code = StorageController().getAzureCode();
    if (code != null) {
      log("code: $code");
    } else {
      log("azure code is null");
    }
  }

  Future<Map<String, String>> headers(
      {bool? includeApplicationTypeJson,
      required bool includeToken,
      bool isRoleProvider = false}) async {
    Map<String, String> header = {};
    if (includeApplicationTypeJson != null && includeApplicationTypeJson) {
      header['Content-Type'] = 'application/json; charset=UTF-8';
    }
    if (includeToken) {
      final String? token = await validateAndGetToken();
      if (token != null) {
        header['Authorization'] = 'Bearer $token}';
      }
    }
    if (isRoleProvider) {
      header['Role'] = 'Provider';
    } else {
      header['Role'] = 'Consumer';
    }
    return header;
  }

  Future<String?> validateAndGetToken() async {
    final String? token = StorageController().getToken();
    if (token != null) {
      bool hasExpired = JwtDecoder.isExpired(token);
      if (hasExpired) {
        final String? getSavedCode = StorageController().getAzureCode();
        if (getSavedCode != null) {
          final String? newToken = await refreshToken(getSavedCode);
          if (newToken != null) {
            return newToken;
          } else {
            return null;
          }
        } else {
          log('Error while getting the saved code in JWT controller');
          return null;
        }
      }
    } else {
      return null;
    }
  }

  Future<String?> refreshToken(String code) async {
    String clientID = "6b9f491d-95c3-4451-96f6-5ef576e6d372";
    String redirectUri =
        "msauth://com.aarudam.provider/Hm6D8akkqqXCLoY86TxkZqaZyPw%3D";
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
        log('Requested jwt token successfully with token : $token');
        return token;
      } else {
        log('Error while getting the new token in JWT controller');
      }
    } catch (e) {
      log('Error in getting new token in JWT controller: $e');
    }
  }
}
