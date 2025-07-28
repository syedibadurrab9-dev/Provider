import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/add_award_popup.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/add_certificate_popup.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/new_login_screen.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/core/widgets/gradient_progress.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_1.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_2.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_3.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_4.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_5.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_6.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/forms/personal_info_form_7.dart';
import 'package:jothidam/app/features/dashboard/data/models/dashboard_option.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';

import '../controllers/account_setup_controller.dart';
import '../../../../colorconstant.dart';
import '../../../../../core/widgets/customButtonGradient.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';
import '../widgets/profile_picture_upload_dialog.dart';

class AccountSetupProvider extends StatelessWidget {
  const AccountSetupProvider({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AccountSetupProviderController>();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        controller.backForm();
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size(double.maxFinite, 110),
            child: CustomHeader(
              title: 'Set-up Account',
              onBackPressed: () {
                if (controller.currentFormIndex == 0) {
                  Get.dialog(DialogPopup(
                    text: 'Are you sure to abort the signup process?',
                    onConfirm: () {
                      DashboardController().signOut().then((value) {
                        Get.offAll(() => NewLoginScreen());
                      });
                    },
                  ));
                  return;
                }
                controller.backForm();
              },
            ),
          ),
          // extendBody: true,
          // resizeToAvoidBottomInset: true,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    GetBuilder<AccountSetupProviderController>(
                      id: 'progress',
                      builder: (controller) {
                        return GradientProgressIndicator(
                          isRed: controller.isGradientColorRed,
                          strokeWidth: 5,
                          radius: 65,
                          colors: AppColors.kAppGradient,
                          progress: controller.progress,
                        );
                      },
                    ),
                    GetBuilder<AccountSetupProviderController>(
                      id: 'pickImage',
                      builder: (controller) {
                        return CircleAvatar(
                          radius: 55,
                          backgroundImage: controller.userModel
                                      .profilePictureUrl?.isNotEmpty ==
                                  true
                              ? FileImage(
                                  File(controller.userModel.profilePictureUrl!))
                              : const AssetImage(ImagesPng.profilePlaceholder),
                        );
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
                            gradient:
                                LinearGradient(colors: AppColors.kAppGradient),
                          ),
                          child: SvgPicture.asset(ImagesSvg.editGradient),
                        ),
                      ),
                    ),
                  ],
                ),
                Dimensions.PADDING_SIZE_10.spaceY,
                GetBuilder<AccountSetupProviderController>(
                    id: 'textName',
                    builder: (_) {
                      return Text('Hi, ${controller.userModel.name ?? ''}',
                          style: FontSize.txt24_600);
                    }),
                Dimensions.PADDING_SIZE_10.spaceY,
                Text(
                  'Take a moment to complete your profile.',
                  style:
                      FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                ),
                Dimensions.PADDING_SIZE_24.spaceY,
                GetBuilder<AccountSetupProviderController>(
                    id: 'PageView',
                    builder: (cont) {
                      return Flexible(
                        child: PageView(
                          controller: cont.pageController,
                          onPageChanged: (index) {
                            cont.currentFormIndex = index;
                            cont.update(['PageView', 'saveAccountSetup']);
                          },
                          physics: const NeverScrollableScrollPhysics(),
                          // Disable swipe gesture
                          children: [
                            PersonalInfoForm1(
                              controller: controller,
                            ),
                            const PersonalInfoForm2(),
                            PersonalInfoForm3(),
                            PersonalInfoForm4(),
                            const PersonalInfoForm5(),
                            PersonalInfoForm6(),
                            PersonalInfoForm7(),
                          ],
                        ),
                      );
                    }),
                // Dimensions.PADDING_SIZE_36.spaceY,
                // Dimensions.PADDING_SIZE_36.spaceY,
                // Dimensions.PADDING_SIZE_10.spaceY,
              ],
            ),
          ),
          bottomNavigationBar: GetBuilder<AccountSetupProviderController>(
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
                                child: AddAwardPopup(),
                              ));
                            }
                            if (controller.isCertificateSection) {
                              Get.dialog(Center(child: AddCertificatePopup()));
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
                          if (controller.currentFormIndex == 5 &&
                              controller.awards.isEmpty) {
                            Get.dialog(DialogPopup(
                              onConfirm: () {
                                Get.back();
                                controller.nextForm(context);
                                return;
                              },
                              text: 'Continue without adding any Award?',
                            ));
                          } else if (controller.currentFormIndex == 6 &&
                              controller.certificates.isEmpty) {
                            Get.dialog(DialogPopup(
                              onConfirm: () {
                                Get.back();
                                controller.nextForm(context);
                                return;
                              },
                              text: 'Continue without adding any certificates?',
                            ));
                          } else {
                            controller.nextForm(context);
                            return;
                          }

                          ///////////////////////////////////////////////////////////////////////////////////////
                        },
                        text: 'Save and next',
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
      ),
    );
  }
}
