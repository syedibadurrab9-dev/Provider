import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/profile_cotroller.dart';
import '../../../../app_utilities.dart';
import '../../../../colorconstant.dart';
import '../../../account_setup_1/presentation/widgets/customTextfield.dart';
import '../../../auth/presentation/widgets/gradient_text.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';
import '../../../../images.dart';

class ProfileForm6 extends StatelessWidget {
  ProfileForm6({super.key});

  final ProfileController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: GetBuilder<ProfileController>(
          id: 'awardsFile',
          builder: (_) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildAwardNameField(context),
                // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                // _buildAwardDateField(context),
                // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                // _buildUploadImageSection(context),
                // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                // _buildAwardsList(context), // List of added awards
                // const SizedBox(height: Dimensions.PADDING_SIZE_16),
                if (controller.awards.isNotEmpty) _buildAwardsList(context),
                const SizedBox(height: Dimensions.PADDING_SIZE_16),
              ],
            );
          }),
    );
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
              Text('awards'.tr, style: FontSize.txt14_600),
              InkWell(
                onTap: () {
                  controller.addAwardTemporarily(context);
                },
                child: GradientText(
                  "add".tr,
                  style: FontSize.txt14_600,
                  gradient: const LinearGradient(
                    colors: AppColors.kAppGradient,
                    stops: [0, 1],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.awardNameController,
            keyboardType: TextInputType.name,
            hintText: 'awards'.tr,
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
        Text('awardDate'.tr, style: FontSize.txt14_600),
        const SizedBox(height: Dimensions.PADDING_SIZE_10),
        CustomTextField(
          borderColor: AppColors.kTransparent,
          keyboardType: TextInputType.none,
          bgColor: AppColors.kWhite,
          hintText: 'ddmmyyyy'.tr,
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
              // Format the date as DD/MM/YYYY before setting it in the controller
              controller.awardDateController.text =
                  DateFormat('dd/MM/yyyy').format(date);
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
            Text('uploadAwardImage'.tr, style: FontSize.txt14_600),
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
            icon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () => controller.removeAwardsFile(file),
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
        child: const Icon(Icons.add, color: Colors.blue),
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
            padding: const EdgeInsets.symmetric(
                vertical: Dimensions.PADDING_SIZE_10),
            child: Text(
              'addedAwards'.tr,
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
                      log('Awards images: ${controller.awards[index].awardFiles}');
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
                            children: [
                              // Award Details
                              if (controller
                                  .awards[index].awardFiles!.isNotEmpty)
                                if (controller
                                    .awards[index].awardFiles![0].fileUrl!
                                    .contains('http'))
                                  CachedNetworkImage(
                                    imageUrl: controller
                                        .awards[index].awardFiles![0].fileUrl!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  )
                                else
                                  Image.file(
                                    File(controller
                                        .awards[index].awardFiles![0].fileUrl!),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                              SizedBox(
                                width: 10,
                              ),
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
                              Spacer(),
                              // Delete Icon Button
                              // if (controller.awards[index].awardFiles != null)
                              //   if (controller.awards[index].awardFiles![0]
                              //               .fileUrl !=
                              //           null &&
                              //       controller.awards[index].awardFiles![0]
                              //           .fileUrl!.isNotEmpty &&
                              //       !controller
                              //           .awards[index].awardFiles![0].fileUrl!
                              //           .contains('http'))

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
                : Center(
                    child: Text(
                      'noAwardsAdded'.tr,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
