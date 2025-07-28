import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/app_size.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
import 'package:jothidam/utilities/images.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_1.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_2.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_3.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_4.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_5.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_6.dart';
import 'package:jothidam/views/accountSetup/personal_info_form_7.dart';
import 'package:jothidam/views/accountSetup/set_charges.dart';
import 'package:jothidam/views/accountSetup/components/gradient_progress.dart';
import 'package:jothidam/views/accountSetup/terms_and_condition.dart';

import '../../controllers/account_setup_controller.dart';
import '../../utilities/colorconstant.dart';
import '../../utilities/customWidgets/customButtonGradient.dart';
import '../../utilities/dimensions.dart';
import '../../utilities/fontsizes.dart';
import 'components/bottom_sheet_profile.dart';

class AccountSetupProvider extends StatelessWidget {
  const AccountSetupProvider({super.key});

  @override
  Widget build(BuildContext context) {
    AccountSetupProviderController controller = Get.find();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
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
                                GetBuilder<AccountSetupProviderController>(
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
                                GetBuilder<AccountSetupProviderController>(
                                  id: 'pickImage',
                                  builder: (controller) {
                                    return CircleAvatar(
                                      radius: 55,
                                      backgroundImage: controller
                                                  .userModel.profilePictureUrl?.isNotEmpty ==
                                              true
                                          ? FileImage(File(controller.userModel.profilePictureUrl!))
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
                                        gradient: LinearGradient(colors: AppColors.kAppGradient),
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
                      GetBuilder<AccountSetupProviderController>(
                          id: 'PageView',
                          builder: (cont) {
                            return Flexible(
                              child: Column(
                                children: [
                                  Flexible(
                                    child: PageView(
                                      controller: cont.pageController,
                                      onPageChanged: (index) {
                                        cont.currentFormIndex = index;
                                        cont.update(['PageView']);
                                      },
                                      physics:
                                          const NeverScrollableScrollPhysics(), // Disable swipe gesture
                                      children: [
                                        PersonalInfoForm1(
                                          controller: controller,
                                        ),
                                        const PersonalInfoForm2(),
                                        PersonalInfoForm3(),
                                        PersonalInfoForm4(),
                                        PersonalInfoForm5(),
                                        PersonalInfoForm6(),
                                        PersonalInfoForm7(),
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
        bottomNavigationBar: GetBuilder<AccountSetupProviderController>(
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
