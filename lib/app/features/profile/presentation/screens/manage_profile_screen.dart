import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/profile/presentation/widgets/add_award_popup.dart';
import 'package:jothidam/app/config/cache/profile/presentation/widgets/add_certificate_popup.dart';
import 'package:jothidam/app/config/cache/profile/presentation/widgets/update_picture_dialog.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/gradient_progress.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_1.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_2.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_3.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_4.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_5.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_6.dart';
import 'package:jothidam/app/config/cache/profile/presentation/forms/profile_form_7.dart';
import 'package:jothidam/app/config/cache/profile/presentation/screens/update_charges_screen.dart';

import '../controllers/profile_cotroller.dart';
import '../../../../colorconstant.dart';
import '../../../../../core/widgets/customButtonGradient.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';

class ManageProfileScreen extends StatelessWidget {
  const ManageProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileController controller = Get.find();
    controller.initializeData();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (controller.currentFormIndex == 0) {
          Get.back();

          // Get.delete<ProfileController>();

          return;
        }
        controller.backForm();
      },
      child: GetBuilder<ProfileController>(
        init: ProfileController(),
        builder: (controller) {
          return Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size(double.maxFinite, 110),
              child: CustomHeader(
                title: 'Update-Profile',
                onBackPressed: () {
                  if (controller.currentFormIndex == 0) {
                    Get.back();

                    return;
                  }
                  controller.backForm();
                },
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      GetBuilder<ProfileController>(
                        id: 'progress',
                        builder: (controller) {
                          return GradientProgressIndicator(
                            isRed: false,
                            strokeWidth: 5,
                            radius: 65,
                            colors: AppColors.kAppGradient,
                            progress: controller.progress,
                          );
                        },
                      ),
                      GetBuilder<ProfileController>(
                        id: 'pickImage',
                        builder: (controller) {
                          String? profilePictureUrl =
                              controller.userModel.profilePictureUrl;

                          return profilePictureUrl == null ||
                                  profilePictureUrl.isEmpty
                              ? CircleAvatar(
                                  radius: 55,
                                  backgroundImage: const AssetImage(
                                      ImagesPng.profilePlaceholder),
                                )
                              : profilePictureUrl.contains('http')
                                  ? CachedNetworkImage(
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
                                      imageBuilder: (context, imageProvider) =>
                                          CircleAvatar(
                                        radius: 55,
                                        backgroundImage: imageProvider,
                                      ),
                                    )
                                  : CircleAvatar(
                                      radius: 55,
                                      backgroundImage: FileImage(
                                        File(profilePictureUrl),
                                      ),
                                    );
                        },
                      ),
                      Positioned(
                        bottom: 10,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            UpdatePictureDialog(controller)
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
                            child: SvgPicture.asset(ImagesSvg.editGradient),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Dimensions.PADDING_SIZE_10.spaceY,
                  GetBuilder<ProfileController>(
                      id: 'textName',
                      builder: (_) {
                        return Text(
                            '${'hi'.tr}, ${controller.userModel.name ?? ''}',
                            style: FontSize.txt24_600);
                      }),
                  Dimensions.PADDING_SIZE_10.spaceY,
                  Text(
                    '*Some info cannot be updated',
                    style:
                        FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  ),
                  Dimensions.PADDING_SIZE_24.spaceY,
                  GetBuilder<ProfileController>(
                      id: 'PageViewProfile',
                      builder: (cont) {
                        return Flexible(
                          child: Column(
                            children: [
                              Flexible(
                                child: PageView(
                                  controller: cont.pageController,
                                  onPageChanged: (index) {
                                    cont.currentFormIndex = index;
                                    cont.update(['PageViewProfile']);
                                  },
                                  physics: const NeverScrollableScrollPhysics(),
                                  // Disable swipe gesture
                                  children: [
                                    ProfileForm1(),
                                    const ProfileForm2(),
                                    ProfileForm3(),
                                    ProfileForm4(),
                                    const ProfileForm5(),
                                    ProfileForm6(),
                                    const ProfileForm7(),
                                    UpdateChargesScreen(),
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
            bottomNavigationBar: GetBuilder<ProfileController>(
                id: 'saveAccountSetup',
                builder: (_) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (controller.currentFormIndex == 5 ||
                          controller.currentFormIndex == 6)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: Dimensions.PADDING_SIZE_5,
                              horizontal: Dimensions.PADDING_SIZE_16),
                          child: CustomButtonGradient(
                            onTap: () {
                              if (controller.isAwardSection) {
                                Get.dialog(Center(
                                  child: UpdateAwardPopup(),
                                ));
                              }
                              if (controller.isCertificateSection) {
                                Get.dialog(
                                    Center(child: UpdateCertificatePopup()));
                              }
                            },
                            text: controller.isAwardSection
                                ? 'Add Award'
                                : 'Add Certificate',
                            isHowllowBox: true,
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: Dimensions.PADDING_SIZE_16,
                            horizontal: Dimensions.PADDING_SIZE_16),
                        child: CustomButtonGradient(
                          onTap: () {
                            controller.nextForm(context);
                          },
                          text: 'saveAndNext'.tr,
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
                  );
                }),
          );
        },
      ),
    );
  }
}
