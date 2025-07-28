import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/app/config/app_utilities.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/controllers/account_setup_controller.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/gradient_text.dart';
import 'package:jothidam/app/config/cache/profile/presentation/controllers/profile_cotroller.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

class UpdateCertificatePopup extends StatelessWidget {
  UpdateCertificatePopup({super.key});
  final ProfileController controller = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    controller.isCertificateBtnDisabled = true;
    return GetBuilder<ProfileController>(
        id: 'certificateFile',
        builder: (_) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Material(
              color: const Color.fromARGB(255, 250, 250, 250),
              borderRadius: BorderRadius.circular(Dimensions.PADDING_SIZE_10),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 5),
                              child: Text(
                                'Add Certificate',
                                style: FontSize.txt18_600,
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: () {
                                if (controller.filesCertificate.isNotEmpty) {
                                  controller.filesCertificate.clear();
                                }
                                controller.certificateDateController.clear();
                                controller.certificateNameController.clear();
                                Get.back();
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 5),
                                height: 25,
                                width: 25,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        width: 2, color: Colors.black)),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Image.asset('assets/png/cross.png'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 3,
                      ),
                      Divider(
                        color: Colors.grey,
                      ),
                      _buildCertificateNameField(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      _buildCertificateDateField(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      _buildUploadImageSection(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      // _buildCertificatesList(context),
                      // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      CustomButtonGradient(
                          isDisabled: controller.isCertificateBtnDisabled,
                          onTap: () {
                            if (controller.isCertificateBtnDisabled) {
                              return;
                            }
                            if (controller.certificateNameController.text
                                    .isNotEmpty &&
                                controller.certificateDateController.text
                                    .isNotEmpty) {
                              controller.addCertificateTemporarily(context);
                              Get.back();
                            } else {
                              Get.dialog(DialogPopup(
                                onConfirm: () {
                                  Get.back();
                                  Get.back();
                                  // controller.nextForm(context);
                                },
                                text:
                                    'Not all details are filled. Continue without adding this award?',
                              ));
                            }
                          },
                          text: 'Add Certificate')
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  Widget _buildCertificateNameField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Certificate name', style: FontSize.txt14_600),
              // InkWell(
              //   onTap: () {
              //     controller.addCertificateTemporarily(context);
              //   },
              //   child: const GradientText(
              //     "Add more",
              //     style: FontSize.txt14_600,
              //     gradient: LinearGradient(
              //       colors: AppColors.kAppGradient,
              //       stops: [0, 1],
              //       begin: Alignment.topLeft,
              //       end: Alignment.bottomRight,
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.certificateNameController,
            keyboardType: TextInputType.name,
            hintText: 'Certificate',
            bgColor: AppColors.kWhite,
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateDateField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Certificate date', style: FontSize.txt14_600),
        const SizedBox(height: Dimensions.PADDING_SIZE_10),
        CustomTextField(
          borderColor: AppColors.kTransparent,
          keyboardType: TextInputType.none,
          bgColor: AppColors.kWhite,
          hintText: 'DD/MM/YYYY',
          style: FontSize.txt12_400,
          suffixIcon: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [SvgPicture.asset(ImagesSvg.calendar)],
          ),
          hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
          onTap: () async {
            DateTime? date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              if (controller.certificateNameController.text.isEmpty) {
                Get.snackbar('No Certificate name',
                    'Please enter certificate name first',
                    colorText: Colors.white, backgroundColor: AppColors.kBlue);
                return;
              }
              // Format the date as DD/MM/YYYY before setting it in the controller
              controller.certificateDateController.text =
                  DateFormat('dd/MM/yyyy').format(date);
              if (controller.certificateNameController.text.isNotEmpty) {
                controller.isCertificateBtnDisabled = false;
                controller.update(['certificateFile']);
              }
            }
          },
          readOnly: true,
          controller: controller.certificateDateController,
        ),
      ],
    );
  }

  Widget _buildUploadImageSection(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Upload certificate', style: FontSize.txt14_600),
            const SizedBox(height: Dimensions.PADDING_SIZE_8),
            Wrap(
              spacing: Dimensions.PADDING_SIZE_10,
              runSpacing: Dimensions.PADDING_SIZE_10,
              children: controller.filesCertificate
                  .map((file) => _buildFileThumbnail(file))
                  .toList()
                ..add(_buildAddImageButton(context)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFileThumbnail(PlatformFile file) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blueAccent),
            image: DecorationImage(
              image: FileImage(File(file.path!)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: -10,
          top: -10,
          child: IconButton(
            icon: Icon(Icons.cancel, color: Colors.red),
            onPressed: () => controller.removeCertificateFile(file),
          ),
        ),
      ],
    );
  }

  Widget _buildAddImageButton(BuildContext context) {
    if (controller.filesCertificate.length >= 3) {
      return SizedBox.shrink();
    }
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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      controller.addCertificateFiles(result.files);
    }
  }

  Widget _buildCertificatesList(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading
          Padding(
            padding: const EdgeInsets.symmetric(
                vertical: Dimensions.PADDING_SIZE_10),
            child: Text(
              'Added Certificates',
              style: TextStyle(
                fontSize: FontSize.txt16_600.fontSize,
                // Adjust the heading font size
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          // Certificates List Container
          Container(
            padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_10),
            decoration: BoxDecoration(
              color: Colors.white, // White background
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                ),
              ],
            ),
            child: controller.certificates.isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true,
                    // Use shrinkWrap to fit within the given space
                    physics: const NeverScrollableScrollPhysics(),
                    // Disable scrolling inside
                    itemCount: controller.certificates.length,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: Dimensions.PADDING_SIZE_10),
                          // Add padding for spacing
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Certificate Details
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Certificate Name
                                  Text(
                                    controller.certificates[index]
                                            .certificateName ??
                                        '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  // Certificate Date
                                  Text(
                                    formatDate(
                                      DateTime.parse(
                                        controller
                                            .certificates[index].certificateDate
                                            .toString(),
                                      ),
                                    ),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              // Delete Icon Button
                              IconButton(
                                icon: SvgPicture.asset(ImagesSvg.delete),
                                onPressed: () =>
                                    controller.removeCertificate(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : const Center(
                    child: Text(
                      'No certificates added yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
