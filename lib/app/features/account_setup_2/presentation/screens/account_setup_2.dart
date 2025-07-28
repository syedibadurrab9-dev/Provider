import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/gradient_progress.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/set_charges.dart';

import '../controllers/setup_account_controller_2.dart';
import '../../../../config/colorconstant.dart';
import '../../../../core/widgets/customButtonGradient.dart';
import '../../../../config/dimensions.dart';
import '../../../../config/fontsizes.dart';
import '../../../../config/cache/account_setup_1/presentation/widgets/profile_picture_upload_dialog.dart';

class AccountSetupProvider2 extends StatelessWidget {
  const AccountSetupProvider2({super.key});

  @override
  Widget build(BuildContext context) {
    AccountSetupProviderController2 controller = Get.find();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (controller.currentFormIndex > 0) controller.backForm();
      },
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomHeader(
                title: 'Setup Account',
                onBackPressed: () {
                  if (controller.currentFormIndex > 0) {
                    Get.back();

                    return;
                  }
                  controller.backForm();
                },
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(
                      top: Dimensions.PADDING_SIZE_16,
                      left: Dimensions.PADDING_SIZE_16,
                      right: Dimensions.PADDING_SIZE_16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: AppSizes.screenWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                GetBuilder<AccountSetupProviderController2>(
                                  id: 'progress',
                                  builder: (controller) {
                                    return GradientProgressIndicator(
                                      strokeWidth: 5,
                                      radius: 65,
                                      colors: AppColors.kAppGradient,
                                      progress: controller.progress,
                                    );
                                  },
                                ),
                                GetBuilder<AccountSetupProviderController2>(
                                  id: 'pickImage',
                                  builder: (controller) {
                                    final profilePictureUrl =
                                        controller.userModel.profilePictureUrl;

                                    if (profilePictureUrl == null ||
                                        profilePictureUrl.isEmpty) {
                                      // If profilePictureUrl is null or empty, show placeholder image
                                      return const CircleAvatar(
                                        radius: 55,
                                        backgroundImage: AssetImage(
                                            ImagesPng.profilePlaceholder),
                                      );
                                    } else if (File(profilePictureUrl)
                                        .existsSync()) {
                                      // If profilePictureUrl is a valid local file path, show FileImage
                                      return CircleAvatar(
                                        radius: 55,
                                        backgroundImage:
                                            FileImage(File(profilePictureUrl)),
                                      );
                                    } else {
                                      // If profilePictureUrl is a URL, show CachedNetworkImage
                                      return CachedNetworkImage(
                                        imageUrl: profilePictureUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const CircleAvatar(
                                          backgroundColor: Colors.transparent,
                                          radius: 55,
                                          child: CircularProgressIndicator(),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            const CircleAvatar(
                                          radius: 55,
                                          backgroundImage: AssetImage(
                                              ImagesPng.profilePlaceholder),
                                        ),
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                CircleAvatar(
                                          radius: 55,
                                          backgroundImage: imageProvider,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                Positioned(
                                  bottom: 10,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      ProfilePictureUploadDialog(controller)
                                          .showUploadOptions(context);
                                    },
                                    child: Container(
                                      height: 32,
                                      width: 32,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                            colors: AppColors.kAppGradient),
                                      ),
                                      child: SvgPicture.asset(
                                          ImagesSvg.editGradient),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Dimensions.PADDING_SIZE_10.spaceY,
                            const Text(
                                // '${AppLocalizations.of(context)!.hi},',
                                'Hi there',
                                style: FontSize.txt24_600),
                            Dimensions.PADDING_SIZE_10.spaceY,
                            Text(
                              'Take a moment to complete your profile',
                              style: FontSize.txt14_400
                                  .copyWith(color: AppColors.kGraphite),
                            ),
                            Dimensions.PADDING_SIZE_24.spaceY,
                          ],
                        ),
                      ),
                      GetBuilder<AccountSetupProviderController2>(
                          id: 'PageView2',
                          builder: (cont) {
                            return Flexible(
                              child: Column(
                                children: [
                                  Flexible(
                                    child: PageView(
                                      controller: cont.pageController,
                                      onPageChanged: (index) {
                                        cont.currentFormIndex = index;
                                        cont.update(['PageView2']);
                                      },
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      // Disable swipe gesture
                                      children: [
                                        SetChargesScreen(),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            );
                          }),
                    ],
                  ),
                ),
              ),
              Dimensions.PADDING_SIZE_36.spaceY,
              Dimensions.PADDING_SIZE_36.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
            ],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.PADDING_SIZE_16,
                  horizontal: Dimensions.PADDING_SIZE_16),
              child: CustomButtonGradient(
                onTap: () {
                  controller.nextForm(context);
                },
                text: 'Save and Next',
                vertical: 15,
                isLoader: controller.isLoading,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                      colors: AppColors.kDashboardGradient,
                      stops: [0, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                textColor: AppColors.kWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
