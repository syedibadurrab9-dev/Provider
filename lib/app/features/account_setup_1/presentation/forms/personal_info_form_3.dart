import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';

import '../controllers/account_setup_controller.dart';
import '../../../../../core/controllers/permission_handler_controller.dart';

class PersonalInfoForm3 extends StatelessWidget {
  PersonalInfoForm3({super.key});

  final AccountSetupProviderController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Identification'),
          _buildIdentificationOptions(context),
          Dimensions.PADDING_SIZE_16.spaceY,
          _buildUploadIdSection(context),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Text(title, style: FontSize.txt14_600),
    );
  }

  Widget _buildIdentificationOptions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.kWhite,
      ),
      child: GetBuilder<AccountSetupProviderController>(
        id: 'customRadioButton',
        builder: (controller) => Row(
          children: [
            _customRadioButton('Adhar', controller),
            Dimensions.PADDING_SIZE_10.spaceX,
            _customRadioButton('PAN', controller),
            Dimensions.PADDING_SIZE_10.spaceX,
            _customRadioButton('Passport', controller),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadIdSection(BuildContext context) {
    return GetBuilder<AccountSetupProviderController>(
      builder: (controller) {
        if (controller.filesIdentification.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Upload ID', style: FontSize.txt14_600),
              const SizedBox(height: Dimensions.PADDING_SIZE_8),
              Container(
                height: 210,
                padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.kWhite,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () => _pickFile(context),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/icons/upload.gif',
                              height: 110,
                            ),
                            const SizedBox(height: Dimensions.PADDING_SIZE_8),
                          ],
                        ),
                      ),
                    ),
                    const Text('Upload ID', style: FontSize.txt14_600),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Must be of type jpg, jpeg, png',
                          textAlign: TextAlign.center,
                          style:
                              FontSize.txt12_400.copyWith(color: Colors.grey),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          );
        } else {
          return _buildFileThumbnails(context);
        }
      },
    );
  }

  Widget _buildFileThumbnails(BuildContext context) {
    return GetBuilder<AccountSetupProviderController>(
      builder: (fileController) => Wrap(
        spacing: Dimensions.PADDING_SIZE_10,
        runSpacing: Dimensions.PADDING_SIZE_10,
        children: [
          ...fileController.filesIdentification
              .map((file) => _buildFileThumbnail(file, fileController)),
          if (fileController.filesIdentification.length < 3)
            _buildAddImageButton(context),
        ],
      ),
    );
  }

  Widget _buildFileThumbnail(
      PlatformFile file, AccountSetupProviderController controller) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blueAccent),
            color: AppColors.kGrey,
          ),
          child: file.extension == 'pdf'
              ? const Icon(Icons.picture_as_pdf, color: Colors.red)
              : Image.file(
                  File(file.path!),
                  fit: BoxFit.cover,
                ),
        ),
        Positioned(
          right: -10,
          top: -10,
          child: IconButton(
            icon: Icon(Icons.cancel, color: Colors.red),
            onPressed: () => controller.removeIdentificationFile(file),
          ),
        ),
      ],
    );
  }

  Widget _buildAddImageButton(BuildContext context) {
    return InkWell(
      onTap: () => _pickFile(context),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blueAccent),
          color: Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/upload.gif',
              height: 60,
            ),
            SizedBox(height: 5),
            Text(
              'Add image',
              style: FontSize.txt14_600.copyWith(fontSize: 12),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile(BuildContext context) async {
    final permissionGranted = await PermissionHandlerController()
        .checkAndRequestStoragePermission(context);
    if (permissionGranted) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpeg', 'pdf', 'jpg'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        controller.addIdentificationFiles(result.files);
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

  Widget _customRadioButton(
      String title, AccountSetupProviderController controller) {
    final isSelected = controller.selectedIdentification == title;
    return InkWell(
      onTap: () => controller.setIdentification(title),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 25,
            width: 25,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.kBlue : AppColors.kGrey,
                width: 2,
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(10),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: AppColors.kAppGradient,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(title),
        ],
      ),
    );
  }
}
