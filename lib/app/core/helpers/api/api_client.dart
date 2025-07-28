import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../../../config/AppConstants.dart';
import '../response/error_response.dart';

class ApiClient extends GetxService {
  final String appBaseUrl;
  final GetStorage storage;
  static const String noInternetMessage =
      'Connection to API server failed due to internet connection';
  final int timeoutInSeconds = 30;
  String apiToken = "";

  Map<String, String> _mainHeaders =
      {}; // Initialize _mainHeaders as an empty map
  ApiClient({required this.appBaseUrl, required this.storage}) {
    apiToken = storage.read(LocalConstants.TokenData) ?? "";

    updateHeader(
      apiToken,
    );
  }

  void updateHeader(
    String token,
  ) {
    _mainHeaders = {
      'Content-Type': 'application/json; charset=UTF-8',
      // AppConstants.LOCALIZATION_KEY: languageCode ?? AppConstants.languages[0].languageCode,
      'Authorization': 'Bearer $token'
    };
  }

  Future<Response> getData(String uri, {Map<String, String>? headers}) async {
    Map<String, String>? headers = await Get.find<JWTController>()
        .headers(includeToken: true, isRoleProvider: true);
    try {
      http.Response response = await http
          .get(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            headers: headers,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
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
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> patchData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    try {
      http.Response response = await http
          .patch(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: await Get.find<JWTController>()
                .headers(includeToken: true, isRoleProvider: true),
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      return handleResponse(response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    try {
      http.Response response = await http
          .post(
            // Uri.parse(appBaseUrl + uri),
            Uri.parse(uri),
            body: jsonEncode(body),
            headers: await Get.find<JWTController>()
                .headers(includeToken: true, isRoleProvider: true),
          )
          .timeout(const Duration(seconds: 180));

      return handleResponse(response, uri);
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
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postDataFile(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    try {
      http.Response response = await http
          .post(
            Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: await Get.find<JWTController>()
                .headers(includeToken: true, isRoleProvider: true),
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      if (response.statusCode == 200) {
        // Handle file response
        return saveFileFromResponse(response, uri);
      } else {
        return handleResponse(response, uri);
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
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> saveFileFromResponse(
      http.Response response, String uri) async {
    try {
      // Get the directory to save the file
      Directory directory = await getApplicationDocumentsDirectory();
      String filePath = '${directory.path}/generated_audio.mp3';

      // Write the response body to a file
      File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      return Response(
          statusCode: response.statusCode,
          body: filePath,
          statusText: 'File saved successfully');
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
      return const Response(statusCode: 1, statusText: 'Failed to save file');
    }
  }

  Future<Response> putData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    try {
      http.Response response = await http
          .put(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: await Get.find<JWTController>()
                .headers(includeToken: true, isRoleProvider: true),
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      return handleResponse(response, uri);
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
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postMultipartData(
      String uri, Map<String, String> body, List<MultipartBody> multipartBody,
      {Map<String, String>? headers}) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(uri));
      // var request = http.MultipartRequest('POST', Uri.parse('$appBaseUrl$uri'));
      request.headers.addAll(headers ?? {});

      for (MultipartBody multipart in multipartBody) {
        if (multipart.file != null) {
          if (kIsWeb) {
            Uint8List bytes = await multipart.file!.readAsBytes();
            var multipartFile = http.MultipartFile(
              multipart.key,
              multipart.file!.readAsBytes().asStream(),
              bytes.length,
              filename: basename(multipart.file!.path),
              // contentType: http.MediaType('image', 'jpg'),
            );
            request.files.add(multipartFile);
          } else {
            File file = File(multipart.file!.path);
            var multipartFile = http.MultipartFile(
              multipart.key,
              file.readAsBytes().asStream(),
              file.lengthSync(),
              filename: basename(file.path),
            );
            request.files.add(multipartFile);
          }
        }
      }

      request.fields.addAll(body);
      http.Response response =
          await http.Response.fromStream(await request.send());
      return handleResponse(response, uri);
    } catch (e) {
      log("Error : $e");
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
      String error = e.toString();
      return Response(statusCode: 1, statusText: error);
    }
  }

  Future<Response> deleteData(String uri,
      {Map<String, String>? headers}) async {
    try {
      http.Response response = await http
          .delete(
            Uri.parse(appBaseUrl + uri),
            headers: await Get.find<JWTController>()
                .headers(includeToken: true, isRoleProvider: true),
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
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
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Response handleResponse(http.Response response, String uri) {
    dynamic body;
    // try {
    //   body = jsonDecode(response.body);
    // } catch (e) {

    // }
    log('response : ${response.statusCode} and ${response.body}');

    Response response0 = Response(
      body: body ?? response.body,
      bodyString: response.body,
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );
    if (response0.statusCode != 200 && response0.body != null) {
      if (response0.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
        response0 = Response(
            statusCode: response0.statusCode,
            body: response0.body,
            statusText: errorResponse.errors[0].message);
      } else if (response0.body.toString().startsWith('{message')) {
        response0 = Response(
            statusCode: response0.statusCode,
            body: response0.body,
            statusText: response0.body['message']);
      }
    } else if (response0.statusCode != 200 && response0.body == null) {
      response0 = const Response(statusCode: 0, statusText: noInternetMessage);
    }

    return response0;
  }
}

class MultipartBody {
  final String key;
  final File? file;

  MultipartBody({required this.key, this.file});
}
