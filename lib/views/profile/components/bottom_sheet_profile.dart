import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jothidam/controllers/profile_cotroller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../../utilities/images.dart';

class ProfilePictureUploadDialog {
  final dynamic controller;

  ProfilePictureUploadDialog(String accountSetupType) : controller = Get.find<ProfileController>();

  void showUploadOptions(BuildContext context) {
    final localization = AppLocalizations.of(context)!; // Localizations access
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(localization.uploadProfilePicture,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
              ),
              Divider(thickness: 1),
              ListTile(
                leading: SvgPicture.asset(ImagesSvg.camera),
                title: Text(localization.takePicture),
                onTap: () {
                  _pickImage(context, ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: SvgPicture.asset(ImagesSvg.gallery),
                title: Text(localization.chooseFromGallery),
                onTap: () {
                  _pickImage(context, ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading:
                    SvgPicture.asset(_isDeleteEnabled() ? ImagesSvg.delete : ImagesSvg.deleteGrey),
                title: Text(localization.deletePicture,
                    style: TextStyle(color: _isDeleteEnabled() ? Colors.red : Colors.grey)),
                onTap: _isDeleteEnabled()
                    ? () {
                        _deleteImage(context);
                        Navigator.of(context).pop();
                      }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isDeleteEnabled() {
    return controller.userModel.profilePictureUrl != null &&
        controller.userModel.profilePictureUrl != '';
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    var permissionStatus = await _requestPermission(source);
    if (permissionStatus) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        _saveImageToController(File(pickedFile.path)); // Save the file to the controller
      }
    }
  }

  Future<bool> _requestPermission(ImageSource source) async {
    if (source == ImageSource.camera) {
      return await Permission.camera.request().isGranted;
    } else {
      return await Permission.photos.request().isGranted;
    }
  }

  void _saveImageToController(File imageFile) {
    controller.userModel.profilePictureUrl = imageFile.path;
    controller.update(['pickImage']);
  }

  void _deleteImage(BuildContext context) {
    final localization = AppLocalizations.of(context)!; // Localizations access

    // Implement the deletion logic
    controller.userModel.profilePictureUrl = null;
    controller.update(['pickImage']);
    // Show a confirmation snackbar or something similar
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(localization.pictureDeleted)));
  }
}
