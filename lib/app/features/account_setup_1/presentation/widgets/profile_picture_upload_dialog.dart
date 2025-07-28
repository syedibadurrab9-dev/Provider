import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../images.dart';

class ProfilePictureUploadDialog {
  final dynamic controller;

  ProfilePictureUploadDialog(this.controller);

  void showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Upload profile picture',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        height: 25,
                        width: 25,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(width: 2, color: Colors.black)),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Image.asset('assets/png/cross.png'),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 10),
              Divider(
                indent: 10,
                endIndent: 10,
                thickness: 2,
                color: Colors.grey.withOpacity(0.5),
              ),
              ListTile(
                leading: SvgPicture.asset(ImagesSvg.camera),
                title: const Text('Take a picture'),
                onTap: () {
                  _pickImage(context, ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: SvgPicture.asset(ImagesSvg.gallery),
                title: const Text('Choose from gallery'),
                onTap: () {
                  _pickImage(context, ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: SvgPicture.asset(_isDeleteEnabled()
                    ? ImagesSvg.delete
                    : ImagesSvg.deleteGrey),
                title: Text('Delete picture',
                    style: TextStyle(
                        color: _isDeleteEnabled() ? Colors.red : Colors.grey)),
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
    // if (source == ImageSource.gallery) {
    //   try {
    //     await ProfilePictureController.pickSavedImage(context);

    //     return;
    //   } catch (e) {

    //   }
    // }
    //  var permissionStatus = await _requestPermission(source); //! this line is causing issue of profile picture not opening
    if (true) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        _saveImageToController(
            File(pickedFile.path)); // Save the file to the controller
      }
    }
  }

  Future<bool> _requestPermission(ImageSource source) async {
    if (Platform.isAndroid) {
      if (source == ImageSource.camera) {
        return await Permission.camera.request().isGranted;
      } else {
        var permission = await Permission.storage.request();
        if (permission.isGranted) {
          return true;
        } else if (permission.isPermanentlyDenied) {
          // Open App Settings if permission is permanently denied
        }
        return false;
      }
    } else {
      return source == ImageSource.camera
          ? await Permission.camera.request().isGranted
          : await Permission.photos.request().isGranted;
    }
  }

  void _saveImageToController(File imageFile) {
    controller.userModel.profilePictureUrl = imageFile.path;
    controller.update(['pickImage']);
  }

  void _deleteImage(BuildContext context) {
    // Localizations access

    // Implement the deletion logic
    controller.userModel.profilePictureUrl = null;
    controller.update(['pickImage']);
    // Show a confirmation snackbar or something similar
    Get.snackbar('Success', 'Profile picture deleted successfully',
        backgroundColor: AppColors.kGreen, colorText: Colors.white);
  }
}
