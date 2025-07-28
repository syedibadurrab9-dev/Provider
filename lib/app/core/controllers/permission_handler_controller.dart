import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHandlerController {
  Future<bool> checkAndRequestStoragePermission(BuildContext context) async {
    if (Platform.isAndroid) {
      if (await _isAndroid13OrAbove()) {
        return await _requestMediaPermissions(context);
      } else {
        return await _requestStoragePermission(context);
      }
    } else if (Platform.isIOS) {
      return await _requestIOSPermission(context);
    }
    return false; // Unsupported platform
  }

  Future<bool> _isAndroid13OrAbove() async {
    try {
      final version = await _getAndroidVersion();
      return version >= 33;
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
      return false;
    }
  }

  Future<int> _getAndroidVersion() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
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
      return 0;
    }
  }

  Future<bool> _requestMediaPermissions(BuildContext context) async {
    try {
      PermissionStatus imagesStatus = await Permission.photos.status;
      PermissionStatus videosStatus = await Permission.videos.status;
      PermissionStatus audioStatus = await Permission.audio.status;

      if (imagesStatus.isGranted &&
          videosStatus.isGranted &&
          audioStatus.isGranted) {
        return true;
      }

      if (!imagesStatus.isGranted) {
        imagesStatus = await Permission.photos.request();
      }
      if (!videosStatus.isGranted) {
        videosStatus = await Permission.videos.request();
      }
      if (!audioStatus.isGranted) {
        audioStatus = await Permission.audio.request();
      }

      if (imagesStatus.isGranted &&
          videosStatus.isGranted &&
          audioStatus.isGranted) {
        return true;
      } else if (imagesStatus.isDenied ||
          videosStatus.isDenied ||
          audioStatus.isDenied) {
        await _showPermissionDialog(context, 'Permissions needed',
            'Please give storage access permission to continue.');
      } else if (imagesStatus.isPermanentlyDenied ||
          videosStatus.isPermanentlyDenied ||
          audioStatus.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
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
      return false;
    }
  }

  Future<bool> _requestStoragePermission(BuildContext context) async {
    try {
      PermissionStatus status = await Permission.storage.status;

      if (status.isGranted) {
        return true;
      }

      status = await Permission.storage.request();

      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        await _showPermissionDialog(context, 'Permissions needed',
            'Please give storage access permission to continue.');
      } else if (status.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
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
      return false;
    }
  }

  Future<bool> _requestIOSPermission(BuildContext context) async {
    try {
      PermissionStatus status = await Permission.photos.status;

      if (status.isGranted) {
        return true;
      }

      status = await Permission.photos.request();

      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        await _showPermissionDialog(context, 'Permissions needed',
            'Please give storage access permission to continue.');
      } else if (status.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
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
      return false;
    }
  }

  Future<void> _showPermissionDialog(
      BuildContext context, String title, String message) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Go to Settings'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSettingsDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: const Text('Please enable permissions in app settings.'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Go to Settings'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
