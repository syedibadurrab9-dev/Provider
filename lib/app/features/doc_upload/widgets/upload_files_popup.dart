import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/features/doc_upload/controller/call_document_controller.dart';

class UploadFilesPopup extends StatelessWidget {
  final String callId;
  const UploadFilesPopup({super.key, required this.callId});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: GetBuilder<CallDocumentController>(
          init: CallDocumentController(),
          builder: (controller) {
            return SizedBox(
              // height: Get.mediaQuery.size.height * 0.8,
              width: Get.mediaQuery.size.width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildUploadFilesSection(context),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 3),
                      controller.isUploading
                          ? const CircularProgressIndicator(
                              strokeAlign: -5,
                              strokeCap: StrokeCap.round,
                            )
                          : const SizedBox.shrink(),
                      TextButton(
                        onPressed: controller.callFiles.isEmpty ||
                                controller.isUploading
                            ? null
                            : () {
                                controller.uploadDocs(context, callId);
                              },
                        child:
                            Text(controller.isUploading ? 'Sending' : 'Send'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          }),
    );
  }
}

Widget _buildUploadFilesSection(BuildContext context) {
  return GetBuilder<CallDocumentController>(
    init: CallDocumentController(),
    builder: (controller) {
      if (controller.filesIdentification.isEmpty) {
        return Container(
          margin: const EdgeInsetsDirectional.symmetric(
              horizontal: 10, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              InkWell(
                onTap: () => controller.pickFile(context),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icons/upload.gif',
                      height: 110,
                    ),
                    const SizedBox(height: Dimensions.PADDING_SIZE_8),
                  ],
                ),
              ),
              const Text('Tap to send document(s)', style: FontSize.txt14_600),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Must be of type jpg, jpeg, png\nMax 6 files allowed',
                  textAlign: TextAlign.center,
                  style: FontSize.txt12_400.copyWith(color: Colors.grey),
                ),
              )
            ],
          ),
        );
      } else {
        return _buildFileThumbnails(context);
      }
    },
  );
}

Widget _buildFileThumbnails(BuildContext context) {
  return GetBuilder<CallDocumentController>(
    init: CallDocumentController(),
    builder: (fileController) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      child: Wrap(
        spacing: Dimensions.PADDING_SIZE_10,
        runSpacing: Dimensions.PADDING_SIZE_10,
        children: [
          ...fileController.filesIdentification
              .map((file) => _buildFileThumbnail(file, fileController)),
          if (fileController.filesIdentification.length < 6 &&
              !fileController.isUploading)
            _buildAddImageButton(context, fileController),
        ],
      ),
    ),
  );
}

Widget _buildFileThumbnail(
    PlatformFile file, CallDocumentController controller) {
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
        child: controller.isUploading
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.cancel, color: Colors.red),
                onPressed: () => controller.removeIdentificationFile(file),
              ),
      ),
    ],
  );
}

Widget _buildAddImageButton(
    BuildContext context, CallDocumentController controller) {
  return InkWell(
    onTap: () => controller.pickFile(context),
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
          const SizedBox(height: 5),
          Text(
            'Add more',
            style: FontSize.txt14_600.copyWith(fontSize: 12),
          )
        ],
      ),
    ),
  );
}
