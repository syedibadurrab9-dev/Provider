import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../controllers/profile_cotroller.dart';
import '../../data/model/user_model.dart';

class ProfileForm3 extends StatelessWidget {
  ProfileForm3({super.key});
  final ProfileController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(localizations.identification),
          _buildIdentificationOptions(context),
          Dimensions.PADDING_SIZE_16.spaceY,
          _buildCachedIdSection(context), // Updated section to use cached images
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
    final localizations = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.kWhite,
      ),
      child: GetBuilder<ProfileController>(
        id: 'customRadioButton',
        builder: (controller) => Row(
          children: [
            _customRadioButton(localizations.adharCard, controller),
            Dimensions.PADDING_SIZE_10.spaceX,
            _customRadioButton(localizations.pAN, controller),
            Dimensions.PADDING_SIZE_10.spaceX,
            _customRadioButton(localizations.passport, controller),
          ],
        ),
      ),
    );
  }

  // Function to display cached images instead of upload functionality
  Widget _buildCachedIdSection(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return GetBuilder<ProfileController>(
      builder: (controller) {
        return _buildFileThumbnails(context);
      },
    );
  }

  Widget _buildFileThumbnails(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (fileController) => Wrap(
        spacing: Dimensions.PADDING_SIZE_10,
        runSpacing: Dimensions.PADDING_SIZE_10,
        children: [
          ...fileController.providerIdentificationFiles
              .map((file) => _buildFileThumbnail(file, fileController)),
        ],
      ),
    );
  }

  // Thumbnail for cached images using CachedNetworkImage
  Widget _buildFileThumbnail(ProviderIdentificationFile file, ProfileController controller) {
    bool isPdf = file.fileUrl?.endsWith('pdf') ?? false;
    bool isNetworkImage = file.fileUrl != null && file.fileUrl!.startsWith('http');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blueAccent),
            color: AppColors.kGrey,
          ),
          child: isPdf
              ? const Icon(Icons.picture_as_pdf, color: Colors.red, size: 50)
              : isNetworkImage
                  ? CachedNetworkImage(
                      imageUrl: file.fileUrl!,
                      placeholder: (context, url) => Center(
                          child:
                              CircularProgressIndicator()), // Show a loader while the image loads
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error), // Error icon if the image fails to load
                      fit: BoxFit.cover,
                    )
                  : Image.asset(
                      // Assuming local images are stored as assets
                      file.fileUrl ?? '',
                      fit: BoxFit.cover,
                    ),
        ),
        // If needed, you can add the remove icon or any other UI as a positioned element
      ],
    );
  }

  // Disabled custom radio button functionality
  Widget _customRadioButton(String title, ProfileController controller) {
    final isSelected = controller.selectedIdentification == title;
    return InkWell(
      onTap: () {
        // Selection change disabled
      },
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
              margin: EdgeInsets.all(3),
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
          SizedBox(width: 10),
          Text(title),
        ],
      ),
    );
  }
}
