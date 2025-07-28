import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;
import 'package:jothidam/app/config/AppConstants.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/controllers/jwt_controller.dart';
import 'package:jothidam/app/core/controllers/permission_handler_controller.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/helpers/api/api_client.dart';
import 'package:jothidam/app/features/doc_upload/model/call_doc.dart';

import 'package:path/path.dart';

class CallDocumentController extends GetxController {
  var filesIdentification = <PlatformFile>[].obs;
  List<CallDocumentFile> callFiles = [];
  bool isUploading = false;
  int noOfFiles = 0;

  Future<String> postMultipartData(
      String uri, Map<String, String> body, MultipartBody multipartBody,
      {Map<String, String>? headers}) async {
    headers = {'Content-Type': 'multipart/form-data'};
    log('666 id : $uri');
    try {
      debugPrint('====> API Call: $uri\nHeader: $headers');
      debugPrint('====> API Body: $body');

      var request = http.MultipartRequest('POST', Uri.parse(uri));

      request.headers.addAll(headers);

      File file = File(multipartBody.file!.path);
      var multipartFile = http.MultipartFile(
        multipartBody.key,
        file.readAsBytes().asStream(),
        file.lengthSync(),
        filename: basename(file.path),
      );
      request.files.add(multipartFile);

      // for (MultipartBody multipart in multipartBody) {
      //   if (multipart.file != null) {
      //     if (kIsWeb) {
      //       Uint8List bytes = await multipart.file!.readAsBytes();
      //       var multipartFile = http.MultipartFile(
      //         multipart.key,
      //         multipart.file!.readAsBytes().asStream(),
      //         bytes.length,
      //         filename: basename(multipart.file!.path),
      //         // contentType: http.MediaType('image', 'jpg'),
      //       );
      //       request.files.add(multipartFile);
      //     } else {
      //       log('we are in else');
      //       File file = File(multipart.file!.path);
      //       var multipartFile = http.MultipartFile(
      //         multipart.key,
      //         file.readAsBytes().asStream(),
      //         file.lengthSync(),
      //         filename: basename(file.path),
      //       );
      //       request.files.add(multipartFile);
      //     }
      //   }
      // }

      request.fields.addAll(body);
      http.Response response =
          await http.Response.fromStream(await request.send());
      if (response.statusCode >= 200 && response.statusCode <= 300) {
        log('response from http : ${response.statusCode} and ${response.body}');
        return response.body;
      } else {
        log(response.body);
        Get.closeAllSnackbars();
        Get.snackbar('Error', 'Unable to uploadfilesplease try again ',
            backgroundColor: AppColors.kRed);
        return '';
      }
    } catch (e) {
      log(e.toString());
      Get.closeAllSnackbars();
      Get.snackbar('Error', 'Unable to upload files please try again ',
          backgroundColor: AppColors.kRed);
      return '';
    }
  }

  Future<void> pickFile(BuildContext context) async {
    final permissionGranted = await PermissionHandlerController()
        .checkAndRequestStoragePermission(context);
    if (permissionGranted) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpeg', 'pdf', 'jpg'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        addIdentificationFiles(result.files);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No file selected')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enable storage permission in app settings.')),
      );
    }
  }

  Future<String> uploadFile(String containerName, List<String> filePaths,
      Map<String, String> formData, String callId) async {
    try {
      log('we are in upload file');
      // Create a list of MultipartBody using the provided file paths
      List<MultipartBody> files = filePaths.map((path) {
        return MultipartBody(
            key: 'file',
            file: File(path)); // 'file' is the field name for each file
      }).toList();
      // Call the postMultipartData function

      String id = StorageController().getStoredId();
      List<String> fileUploadedUrls = [];
      for (int i = 0; i < callFiles.length; i++) {
        String r = await postMultipartData(
          "https://providerdev-cfaxhjhafycydmg4.centralindia-01.azurewebsites.net/aarudam/provider/File/UploadFile",
          formData, // Additional form data you want to send
          files[i], // List of MultipartBody created from file paths
          headers: {
            'Authorization':
                'Bearer ${StorageController().getToken() ?? ''}', // Fetch token from storage
            'Content-Type': 'multipart/form-data',
            // Set content type for multipart
          },
        );
        fileUploadedUrls.add(r);
      }
      log('Uploaded files urls : $fileUploadedUrls');
      log('Uploaded files length : ${fileUploadedUrls.length}');

      if (fileUploadedUrls.length == noOfFiles) {
        await sendUploadedFileUrlsToApi(fileUploadedUrls, callId);
        isUploading = false;
        Get.back();
        update();
        Get.snackbar('Success', 'Files sent successfully',
            colorText: Colors.white, backgroundColor: Colors.green);
      } else {
        isUploading = false;
        Get.back();
        update();
        Get.snackbar('Error', 'Unable to send files, please try again ',
            colorText: Colors.white, backgroundColor: Colors.red);
      }

      return '';
    } catch (e) {
      //TODO: Handle error if needed
      return 'error';
    }
  }

  Future<void> sendUploadedFileUrlsToApi(
      List<String> urls, String callId) async {
    log('Call id : $callId');
    try {
      final List<CallDoc> callDocs =
          urls.map((url) => CallDoc(isProvider: true, url: url)).toList();
      final response = await http.put(
          Uri.parse(
              'https://consumercanadadev-hkhncfbeeudvbvcv.canadacentral-01.azurewebsites.net/aarudam/Call/AddCallDocs'),
          headers: await JWTController().headers(
              includeToken: true,
              includeApplicationTypeJson: true,
              isRoleProvider: false),
          body: jsonEncode({'callId': callId, 'files': callDocs}));
      if (response.statusCode >= 200 && response.statusCode <= 300) {
        log('response sending file urls to api: ${response.statusCode} and ${response.body}');
      } else {
        log(response.body);
        Get.closeAllSnackbars();
        Get.snackbar('Error', 'Unable to send files, please try again ',
            backgroundColor: AppColors.kRed);
      }
    } catch (e) {
      log('Error uploading urls to api : $e');
      Get.closeAllSnackbars();
      Get.snackbar('Error', 'Unable to send files, please try again ',
          backgroundColor: AppColors.kRed);
    }
  }

  Future<bool> uploadFilesAndHandleResponse(
      BuildContext context,
      String containerName,
      List<String> filePaths,
      String callId,
      Map<String, String> formData) async {
    try {
      log('we are in uploadFiles and handle response');
      log('filepaths : $filePaths');
      String response =
          await uploadFile(containerName, filePaths, formData, callId);

      // Handle the response
      if (!response.contains('error')) {
        // Extract the file URL from the response body

        // String fileUrl = response.body; // Assuming resultData contains the URL

        // responseModel =
        //     ResponseModel(true, fileUrl); // Return only the file URL
      } else {
        // If the response status is an error, call the API checker and handle the error

        // ApiChecker.checkApi(response);
        // responseModel = ResponseModel(false, response.body["title"].toString());
      }

      // Update the UI component responsible for file upload

      return true;
    } catch (e) {
      //TODO: show error if needed

      return false;
    }
  }

  Future<void> uploadDocs(BuildContext context, String callId) async {
    List<String> filePaths = callFiles.map((file) => file.fileUrl!).toList();
    isUploading = true;
    update();
    noOfFiles = filePaths.length;
    log('selected files length : $noOfFiles');
    try {
      await uploadFilesAndHandleResponse(
        context,
        'profilepicture',
        filePaths,
        callId,
        {},
      );
    } catch (e) {}
  }

  void addIdentificationFiles(List<PlatformFile> newFiles) {
    if (filesIdentification.length + newFiles.length <= 6) {
      // Add new files to RxList<PlatformFile>
      filesIdentification.addAll(newFiles);

      // Convert and add the new files to providerIdentificationFiles
      List<CallDocumentFile> newProviderFiles = newFiles.map((file) {
        return CallDocumentFile(
            fileUrl: file.path); // Assuming file.path is what you need
      }).toList();

      callFiles
          .addAll(newProviderFiles); // Add to providerIdentificationFiles list

      update();
    }
  }

  void removeIdentificationFile(PlatformFile file) {
    // Remove file from RxList<PlatformFile>
    filesIdentification.remove(file);

    // Remove corresponding ProviderIdentificationFile by matching fileUrl
    callFiles.removeWhere((providerFile) => providerFile.fileUrl == file.path);

    update();
  }
}

class CallDocumentFile {
  String? fileUrl; // Only fileUrl is required

  CallDocumentFile({this.fileUrl});

  factory CallDocumentFile.fromJson(Map<String, dynamic> json) {
    return CallDocumentFile(
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileUrl': fileUrl,
    };
  }

  @override
  String toString() {
    return 'CallDocumentFile(fileUrl: $fileUrl)';
  }
}
