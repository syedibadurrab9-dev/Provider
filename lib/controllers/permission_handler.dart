import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PermissionHandler {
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
      print("Error checking Android version: $e");
      return false;
    }
  }

  Future<int> _getAndroidVersion() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    } catch (e) {
      print("Error getting Android version: $e");
      return 0;
    }
  }

  Future<bool> _requestMediaPermissions(BuildContext context) async {
    try {
      PermissionStatus imagesStatus = await Permission.photos.status;
      PermissionStatus videosStatus = await Permission.videos.status;
      PermissionStatus audioStatus = await Permission.audio.status;

      if (imagesStatus.isGranted && videosStatus.isGranted && audioStatus.isGranted) {
        return true;
      }

      if (!imagesStatus.isGranted) imagesStatus = await Permission.photos.request();
      if (!videosStatus.isGranted) videosStatus = await Permission.videos.request();
      if (!audioStatus.isGranted) audioStatus = await Permission.audio.request();

      final localization = AppLocalizations.of(context)!;

      if (imagesStatus.isGranted && videosStatus.isGranted && audioStatus.isGranted) {
        return true;
      } else if (imagesStatus.isDenied || videosStatus.isDenied || audioStatus.isDenied) {
        await _showPermissionDialog(
            context, localization.permissionNeededTitle, localization.permissionNeededMessage);
      } else if (imagesStatus.isPermanentlyDenied ||
          videosStatus.isPermanentlyDenied ||
          audioStatus.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
    } catch (e) {
      print("Error requesting media permissions: $e");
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

      final localization = AppLocalizations.of(context)!;

      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        await _showPermissionDialog(
            context, localization.permissionNeededTitle, localization.permissionNeededMessage);
      } else if (status.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
    } catch (e) {
      print("Error requesting storage permission: $e");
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

      final localization = AppLocalizations.of(context)!;

      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        await _showPermissionDialog(
            context, localization.permissionNeededTitle, localization.permissionNeededMessage);
      } else if (status.isPermanentlyDenied) {
        await _showSettingsDialog(context);
      }

      return false;
    } catch (e) {
      print("Error requesting iOS permissions: $e");
      return false;
    }
  }

  Future<void> _showPermissionDialog(BuildContext context, String title, String message) async {
    final localization = AppLocalizations.of(context)!;

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: Text(localization.cancelButton),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(localization.goToSettingsButton),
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
    final localization = AppLocalizations.of(context)!;

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localization.permissionRequiredTitle),
          content: Text(localization.permissionRequiredMessage),
          actions: [
            TextButton(
              child: Text(localization.cancelButton),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(localization.goToSettingsButton),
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
