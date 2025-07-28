import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';

import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/skills.dart';

import '../../../../../core/helpers/api/api_client.dart';
import '../model/user_model.dart';

class AccountSetupRepo {
  final ApiClient apiClient;
  final GetStorage storage;

  AccountSetupRepo({required this.apiClient, required this.storage});

  List<Skills> gotSkills = [];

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
      // debug(e);
      return UserModel();
    }
  }

  Future<void> saveUserData(UserModel userData) async {
    await storage.write(LocalConstants.AccountSetup, jsonEncode(userData));
  }

  UserModel? getUserData() {
    UserModel? model = UserModel.fromJson(
        jsonDecode(storage.read(LocalConstants.AccountSetup)));
    return model;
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

  Future<dynamic> addAccountDetail(UserModel userModel) async {
    final httpResponse = await http.post(
        Uri.parse("${ApiConstants.baseUrl}${ApiConstants.POSTPROVIDER}"),
        headers: await Get.find<JWTController>().headers(
            includeToken: true,
            includeApplicationTypeJson: true,
            isRoleProvider: true),
        body: jsonEncode(userModel.toJson()));
    return httpResponse;
    // return await apiClient.postData(
    //     "${ApiConstants.baseUrl}${ApiConstants.POSTPROVIDER}", userModel,
    //     headers: {
    //       'Content-Type': 'application/json; charset=UTF-8',
    //     });
  }

  Future<Response?> uploadFile(String containerName, List<String> filePaths,
      Map<String, String> formData) async {
    try {
      // Create a list of MultipartBody using the provided file paths
      List<MultipartBody> files = filePaths.map((path) {
        return MultipartBody(
            key: 'file',
            file: File(path)); // 'file' is the field name for each file
      }).toList();
      // Call the postMultipartData function

      String id = StorageController().getStoredId();

      Response r = await apiClient.postMultipartData(
        "${ApiConstants.baseUrl}${ApiConstants.POSTPROVIDERFILE}?roleType=Provider&Id=$id",
        formData, // Additional form data you want to send
        files, // List of MultipartBody created from file paths
        headers: {
          // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}', // Fetch token from storage
          'Content-Type': 'multipart/form-data',

          // Set content type for multipart
        },
      );

      return r;
    } catch (e) {
      //TODO: Handle error if needed
      return null;
    }
  }

  Future<dynamic> reAddAccountDetail(UserModel userModel) async {
    log('Email : ${userModel.email}');
    final httpResponse = await http.put(
        Uri.parse(
            "${ApiConstants.baseUrl}${ApiConstants.PUTPROVIDER}/${userModel.email}"),
        headers: await Get.find<JWTController>().headers(
            includeToken: true,
            includeApplicationTypeJson: true,
            isRoleProvider: true),
        body: jsonEncode(userModel.toJson()));

    return httpResponse;
    // return await apiClient.putData(
    //     "${ApiConstants.baseUrl}${ApiConstants.PUTPROVIDER}/${userModel.email}",
    //     userModel,
    //     headers: {
    //       'Content-Type': 'application/json; charset=UTF-8',
    //       // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
    //       // 'Authorization': 'Bearer ${await storage.read(LocalConstants.TokenData)}'
    //     });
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

  Future<List<Skills>> getProviderSkills() async {
    try {
      final response = await http.get(
          headers: await JWTController().headers(
              includeToken: true,
              isRoleProvider: true,
              includeApplicationTypeJson: true),
          Uri.parse('${ApiConstants.baseUrl}/Skill/GetAll'));
      log('Getting provider skills response : ${response.body}');
      List data = jsonDecode(response.body)['resultData'];
      List<Skills> skills = [];
      for (Map<String, dynamic> skill in data) {
        skills.add(Skills.fromJson(skill));
      }

      log('First skill name : ${skills.first.name}');
      gotSkills = skills;
      return skills;
    } catch (e) {
      debugPrint(e.toString());
      return [];
    }
  }
}
