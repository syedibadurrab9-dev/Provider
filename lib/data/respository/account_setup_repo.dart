import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jothidam/data/respository/auth_repo.dart';
import 'package:jothidam/utilities/AppConstants.dart';

import '../../utilities/debug.dart';
import '../api/api_client.dart';
import '../model/user_model.dart';

class AccountSetupRepo {
  final ApiClient apiClient;
  final GetStorage storage;

  AccountSetupRepo({required this.apiClient, required this.storage});

  Future<bool> checkHasData(String value) async {
    final data = await storage.read(value);
    return data != null; // Return true if data exists, false otherwise
  }

  Future<UserModel> readUserData() async {
    try {
      if (await checkHasData(LocalConstants.AccountSetup)) {
        final userData = await storage.read(LocalConstants.AccountSetup);
        return UserModel.fromJson(jsonDecode(userData));
      } else {
        return UserModel();
      }
    } catch (e) {
      debug(e);
      return UserModel();
    }
  }

  Future<void> saveUserData(var userData) async {
    await storage.write(LocalConstants.AccountSetup, jsonEncode(userData));
  }

  Future<void> deleteUserData() async {
    await storage.remove(LocalConstants.AccountSetup);
  }

  Future<void> deleteCurrentPageIndex() async {
    await storage.remove(LocalConstants.CurrentPageIndex);
  }

  Future<void> deleteCurrentPageIndex2() async {
    await storage.remove(LocalConstants.CurrentPageIndex2);
  }

  Future<Response> addAccountDetail(UserModel userModel) async {
    return await apiClient
        .postData("${ApiConstants.BASE_URL2}${ApiConstants.POSTPROVIDER}", userModel, headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    });
  }

  Future<Response> uploadFile(
      String containerName, List<String> filePaths, Map<String, String> formData) async {
    // Create a list of MultipartBody using the provided file paths
    List<MultipartBody> files = filePaths.map((path) {
      return MultipartBody(key: 'file', file: File(path)); // 'file' is the field name for each file
    }).toList();
    // Call the postMultipartData function
    final AuthRepo _authRepo = Get.find();
    String email = await _authRepo.readEmail();
    return await apiClient.postMultipartData(
      "${ApiConstants.BASE_URL2}${ApiConstants.POSTPROVIDERFILE}?email=$email&roleType=Provider",
      formData, // Additional form data you want to send
      files, // List of MultipartBody created from file paths
      headers: {
        // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}', // Fetch token from storage
        'Content-Type': 'multipart/form-data', // Set content type for multipart
      },
    );
  }

  Future<Response> reAddAccountDetail(UserModel userModel) async {
    return await apiClient.putData(
        "${ApiConstants.BASE_URL2}${ApiConstants.PUTPROVIDER}/${userModel.email}", userModel,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
          // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}'
        });
  }

  Future<String> readVerificationStatus() async {
    UserModel model = await readUserData();
    String status = model.status ?? "Rejected";
    return status;
  }

  Future<int> readCurrentPageIndex() async {
    return await storage.read(LocalConstants.CurrentPageIndex) ?? 0;
  }

  Future<int> readCurrentPageIndex2() async {
    return await storage.read(LocalConstants.CurrentPageIndex2) ?? 0;
  }
}
