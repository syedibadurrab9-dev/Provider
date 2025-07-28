import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/app_size.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
import 'package:jothidam/utilities/images.dart';
import 'package:jothidam/views/accountSetup/components/gradient_progress.dart';
import 'package:jothidam/views/profile/profile_form_5.dart';
import 'package:jothidam/views/profile/profile_form_1.dart';
import 'package:jothidam/views/profile/profile_form_2.dart';
import 'package:jothidam/views/profile/profile_form_3.dart';
import 'package:jothidam/views/profile/profile_form_4.dart';
import 'package:jothidam/views/profile/profile_form_6.dart';
import 'package:jothidam/views/profile/profile_form_7.dart';
import 'package:jothidam/views/profile/set_charges.dart';

import '../../../controllers/profile_cotroller.dart';
import '../../../utilities/colorconstant.dart';
import '../../../utilities/customWidgets/customButtonGradient.dart';
import '../../../utilities/dimensions.dart';
import '../../../utilities/fontsizes.dart';

class ManageProfile extends StatelessWidget {
  const ManageProfile({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileController controller = Get.find();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (controller.currentFormIndex == 0) {
          context.pop();
          Get.delete<ProfileController>();

          return;
        }
        controller.backForm();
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
                  if (controller.currentFormIndex == 0) {
                    context.pop();
                    Get.delete<ProfileController>();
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
                                GetBuilder<ProfileController>(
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
                                GetBuilder<ProfileController>(
                                  id: 'pickImage',
                                  builder: (controller) {
                                    final profilePictureUrl =
                                        controller.userModel.profilePictureUrl;

                                    return CachedNetworkImage(
                                      imageUrl: profilePictureUrl ?? '',
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const CircleAvatar(
                                        backgroundColor: Colors.transparent,
                                        radius: 55,
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: (context, url, error) => const CircleAvatar(
                                        radius: 55,
                                        backgroundImage: AssetImage(ImagesPng.profilePlaceholder),
                                      ),
                                      imageBuilder: (context, imageProvider) => CircleAvatar(
                                        radius: 55,
                                        backgroundImage: imageProvider,
                                      ),
                                    );
                                  },
                                ),
                                // Removed upload gesture detector
                              ],
                            ),
                            Dimensions.PADDING_SIZE_10.spaceY,
                            GetBuilder<ProfileController>(
                                id: 'textName',
                                builder: (_) {
                                  return Text(
                                      '${AppLocalizations.of(context)!.hi} ${controller.userModel.name ?? ''}',
                                      style: FontSize.txt24_600);
                                }),
                            Dimensions.PADDING_SIZE_10.spaceY,
                            Text(
                              AppLocalizations.of(context)!.takeAMomentToCompleteYourProfile,
                              style: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                            ),
                            Dimensions.PADDING_SIZE_24.spaceY,
                          ],
                        ),
                      ),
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
                                      physics:
                                          const NeverScrollableScrollPhysics(), // Disable swipe gesture
                                      children: [
                                        ProfileForm1(),
                                        const ProfileForm2(),
                                        ProfileForm3(),
                                        ProfileForm4(),
                                        const ProfileForm5(),
                                        ProfileForm6(),
                                        ProfileForm7(),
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
              ),
              Dimensions.PADDING_SIZE_36.spaceY,
              Dimensions.PADDING_SIZE_36.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
            ],
          ),
        ),
        bottomNavigationBar: GetBuilder<ProfileController>(
            id: 'saveAccountSetup',
            builder: (_) {
              return Column(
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
                      text: AppLocalizations.of(context)!.saveNNext,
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
      ),
    );
  }
}
