import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../../utilities/AppConstants.dart';
import '../model/response/error_response.dart';

class ApiClient extends GetxService {
  final String appBaseUrl;
  final GetStorage storage;
  static const String noInternetMessage =
      'Connection to API server failed due to internet connection';
  final int timeoutInSeconds = 30;
  String apiToken = "";

  Map<String, String> _mainHeaders = {}; // Initialize _mainHeaders as an empty map
  ApiClient({required this.appBaseUrl, required this.storage}) {
    apiToken = storage.read(LocalConstants.TokenData) ?? "";
    debugPrint('Token: $apiToken');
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
    try {
      debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      http.Response _response = await http
          .get(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(_response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> patchData(String uri, dynamic body, {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      debugPrint('====> API Body: $body');
      http.Response _response = await http
          .patch(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      return handleResponse(_response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postData(String uri, dynamic body, {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: ${headers}');
      debugPrint('====> API Body: $body');
      http.Response _response = await http
          .post(
            // Uri.parse(appBaseUrl + uri),
            Uri.parse(uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: 180));

      return handleResponse(_response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postDataFile(String uri, dynamic body, {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      debugPrint('====> API Body: $body');
      http.Response _response = await http
          .post(
            Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      if (_response.statusCode == 200) {
        // Handle file response
        return saveFileFromResponse(_response, uri);
      } else {
        return handleResponse(_response, uri);
      }
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> saveFileFromResponse(http.Response response, String uri) async {
    try {
      // Get the directory to save the file
      Directory directory = await getApplicationDocumentsDirectory();
      String filePath = '${directory.path}/generated_audio.mp3';

      // Write the response body to a file
      File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      return Response(
          statusCode: response.statusCode, body: filePath, statusText: 'File saved successfully');
    } catch (e) {
      return Response(statusCode: 1, statusText: 'Failed to save file');
    }
  }

  Future<Response> putData(String uri, dynamic body, {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      debugPrint('====> API Body: $body');
      http.Response _response = await http
          .put(
            Uri.parse(uri),
            // Uri.parse(appBaseUrl + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      return handleResponse(_response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> postMultipartData(
      String uri, Map<String, String> body, List<MultipartBody> multipartBody,
      {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: $headers');
      debugPrint('====> API Body: $body');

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
      http.Response _response = await http.Response.fromStream(await request.send());
      return handleResponse(_response, uri);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> deleteData(String uri, {Map<String, String>? headers}) async {
    try {
      debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      http.Response _response = await http
          .delete(
            Uri.parse(appBaseUrl + uri),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(_response, uri);
    } catch (e) {
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Response handleResponse(http.Response response, String uri) {
    dynamic _body;
    try {
      _body = jsonDecode(response.body);
    } catch (e) {}
    Response _response = Response(
      body: _body ?? response.body,
      bodyString: response.body.toString(),
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );
    if (_response.statusCode != 200 && _response.body != null && _response.body is! String) {
      if (_response.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse _errorResponse = ErrorResponse.fromJson(_response.body);
        _response = Response(
            statusCode: _response.statusCode,
            body: _response.body,
            statusText: _errorResponse.errors[0].message);
      } else if (_response.body.toString().startsWith('{message')) {
        _response = Response(
            statusCode: _response.statusCode,
            body: _response.body,
            statusText: _response.body['message']);
      }
    } else if (_response.statusCode != 200 && _response.body == null) {
      _response = const Response(statusCode: 0, statusText: noInternetMessage);
    }
    debugPrint('====> API Response: [${_response.statusCode}] $uri\n${_response.body}');
    return _response;
  }
}

class MultipartBody {
  final String key;
  final File? file;

  MultipartBody({required this.key, this.file});
}
