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

final ProfileController controller = Get.find();

class UpdateAwardPopup extends StatelessWidget {
  UpdateAwardPopup({super.key});

  @override
  Widget build(BuildContext context) {
    controller.isAwardBtnDisabled = true;
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Material(
        color: const Color.fromARGB(255, 250, 250, 250),
        borderRadius: BorderRadius.circular(Dimensions.PADDING_SIZE_10),
        child: SingleChildScrollView(
          child: GetBuilder<ProfileController>(
              init: ProfileController(),
              id: 'awardsFile',
              builder: (_) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 5),
                              child: Text(
                                'Add Award',
                                style: FontSize.txt18_600,
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: () {
                                if (controller.fileAwards.isNotEmpty) {
                                  controller.fileAwards.clear();
                                }
                                controller.awardDateController.clear();
                                controller.awardNameController.clear();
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

                      _buildAwardNameField(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      _buildAwardDateField(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      _buildUploadImageSection(context),
                      const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      // _buildAwardsList(context),
                      // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                      CustomButtonGradient(
                          isDisabled: controller.isAwardBtnDisabled,
                          onTap: () {
                            if (controller.isAwardBtnDisabled) return;
                            if (controller
                                    .awardNameController.text.isNotEmpty &&
                                controller
                                    .awardDateController.text.isNotEmpty) {
                              controller.addAwardTemporarily(context);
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
                          text: 'Add Award')
                    ],
                  ),
                );
              }),
        ),
      ),
    );
  }
}

Widget _buildAwardNameField(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Award', style: FontSize.txt14_600),
            // InkWell(
            //   onTap: () {
            //     controller.addAwardTemporarily(context);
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
          controller: controller.awardNameController,
          keyboardType: TextInputType.name,
          hintText: 'Award',
          bgColor: AppColors.kWhite,
          hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
        ),
      ],
    ),
  );
}

Widget _buildAwardDateField(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Award date', style: FontSize.txt14_600),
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
            if (controller.awardNameController.text.isEmpty) {
              Get.snackbar('No Award name', 'Please enter Award name first',
                  colorText: Colors.white, backgroundColor: AppColors.kBlue);
              return;
            }
            // Format the date as DD/MM/YYYY before setting it in the controller
            controller.awardDateController.text =
                DateFormat('dd/MM/yyyy').format(date);
            if (controller.awardNameController.text.isNotEmpty &&
                controller.awardDateController.text.isNotEmpty) {
              controller.isAwardBtnDisabled = false;
              controller.update(['awardsFile']);
            }
          }
        },
        readOnly: true,
        controller: controller.awardDateController,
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
          const Text('Upload image', style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_8),
          Wrap(
            spacing: Dimensions.PADDING_SIZE_10,
            runSpacing: Dimensions.PADDING_SIZE_10,
            children: controller.fileAwards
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
          onPressed: () => controller.removeAwardsFile(file),
        ),
      ),
    ],
  );
}

Widget _buildAddImageButton(BuildContext context) {
  if (controller.fileAwards.length >= 3) {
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
            height: 50,
          ),
          SizedBox(height: 5),
          Text(
            'Add Image',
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
    controller.addAwardsFiles(result.files);
  }
}

Widget _buildAwardsList(BuildContext context) {
  return GetBuilder<ProfileController>(
    builder: (controller) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading
        Padding(
          padding:
              const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
          child: Text(
            'Added Awards',
            style: TextStyle(
              fontSize: FontSize.txt16_600.fontSize,
              // Adjust the heading font size
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),

        // Awards List Container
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
          child: controller.awards.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  // Use shrinkWrap to fit within the given space
                  physics: const NeverScrollableScrollPhysics(),
                  // Disable scrolling inside
                  itemCount: controller.awards.length,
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
                            // Award Details
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Award Name
                                Text(
                                  controller.awards[index].awardName ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                // Award Date
                                Text(
                                  formatDate(
                                    DateTime.parse(
                                      controller.awards[index].awardDate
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
                              onPressed: () => controller.removeAward(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : const Center(
                  child: Text(
                    'No awards added yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
        ),
      ],
    ),
  );
}
