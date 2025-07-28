import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/config/cache/auth/data/repo/auth_repo.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/pending_verification.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/screens/verification_success.dart';

import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';

import 'package:jothidam/app/features/call_history/presentation/screens/call_history_screen.dart';
import 'package:jothidam/app/core/screens/feature_under_development_screen.dart';
import 'package:jothidam/app/features/manage_avalibility/presentation/screens/manage_availability_screen.dart';

import 'package:jothidam/app/config/cache/profile/presentation/controllers/profile_cotroller.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/features/dashboard/presentation/widgets/language_toggle_button.dart';
import 'package:jothidam/app/config/cache/profile/presentation/screens/manage_profile_screen.dart';

import 'package:jothidam/app/features/wallet/presentation/screens/my_wallet_screen.dart';

import '../controllers/dashboard_controller.dart';
import '../../../../config/colorconstant.dart';
import '../../../../config/fontsizes.dart';

class DrawerScreen extends StatelessWidget {
  const DrawerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      init: DashboardController(), // Initialize the controller
      builder: (controller) {
        return Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          // Drawer background width to full screen
          padding: const EdgeInsets.only(top: Dimensions.PADDING_SIZE_10),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImagesPng.dashboardBg),
              // Path to your background image
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Section
                  GetBuilder<DashboardController>(
                    id: 'userInfo', // Updates when the user model is fetched
                    builder: (controller) {
                      return Container(
                        padding: const EdgeInsets.only(
                            left: Dimensions.PADDING_SIZE_16),
                        child: Row(
                          children: [
                            CachedNetworkImage(
                              imageUrl: Get.find<AccountSetupRepo>()
                                      .getUserData()
                                      ?.profilePictureUrl ??
                                  '',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const CircleAvatar(
                                backgroundColor: Colors.transparent,
                                radius: 25,
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  const CircleAvatar(
                                radius: 25,
                                backgroundImage:
                                    AssetImage(ImagesPng.profilePlaceholder),
                              ),
                              imageBuilder: (context, imageProvider) =>
                                  CircleAvatar(
                                radius: 25,
                                backgroundImage: imageProvider,
                              ),
                            ),
                            Dimensions.PADDING_SIZE_16.spaceX,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  controller.userModel.name ?? 'nameHere'.tr,
                                  style: FontSize.txt16_600
                                      .copyWith(color: AppColors.kWhite),
                                ),
                                Dimensions.PADDING_SIZE_16.spaceY,
                                Text(
                                  controller.userModel.email ?? 'emailHere'.tr,
                                  softWrap: true,
                                  style: FontSize.txt16_600
                                      .copyWith(color: AppColors.kWhite),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Dimensions.PADDING_SIZE_32.spaceY,
                  LanguageToggleButton(
                    controller: controller,
                  ),
                  Dimensions.PADDING_SIZE_32.spaceY,
                  ListTile(
                    title: Text(
                      'myMeetings'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      Get.to(() => const MeetingsScreen());

                      // cont.initializedData();
                    },
                  ),
                  ListTile(
                    title: Text(
                      'updateProfile'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      ProfileController cont = Get.find();
                      cont.initializeData();
                      Get.to(() => const ManageProfileScreen());
                    },
                  ),
                  ListTile(
                    title: Text(
                      'updateAvailability'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      Get.to(() => ManageAvailabilityScreen());
                    },
                  ),
                  ListTile(
                    title: Text(
                      'callHistory'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      Get.to(() => CallHistoryScreen());
                    },
                  ),
                  ListTile(
                    title: Text(
                      'earnings'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      Get.to(() => const MyWalletScreen());
                    },
                  ),
                  // ListTile(
                  //   title: Text(
                  //     'settings'.tr,
                  //     style:
                  //         FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  //   ),
                  //   onTap: () {
                  //     Get.to(() => FeatureUnderDevelopmentScreen(
                  //           title: 'notAvailable'.tr,
                  //           subtitle: 'noFigmaDesignFound'.tr,
                  //         ));
                  //   },
                  // ),
                  ListTile(
                    title: Text(
                      'logout'.tr,
                      style:
                          FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                    ),
                    onTap: () {
                      final controller = Get.find<DashboardController>();
                      controller.showLogoutConfirmationDialog(context);
                    },
                  ),
                  // if (kDebugMode)
                  //   ListTile(
                  //     leading: Icon(
                  //       Icons.warning,
                  //       color: Colors.red,
                  //     ),
                  //     title: Text(
                  //       'For developer only',
                  //       style: FontSize.txt14_600
                  //           .copyWith(color: Color.fromARGB(255, 107, 2, 2)),
                  //     ),
                  //     onTap: () {
                  //       if (!kDebugMode) {
                  //         Get.snackbar(
                  //             'Danger', 'This feature is under development',
                  //             backgroundColor: Colors.red,
                  //             colorText: Colors.white);
                  //       } else {
                  //         // Get.to(() => ViewCallDocScreen());
                  //       }
                  //     },
                  //   ),
                  // if (kDebugMode)
                  //   ListTile(
                  //     leading: Icon(
                  //       Icons.warning,
                  //       color: Colors.red,
                  //     ),
                  //     title: Text(
                  //       'For developer only',
                  //       style: FontSize.txt14_600
                  //           .copyWith(color: Color.fromARGB(255, 107, 2, 2)),
                  //     ),
                  //     onTap: () {
                  //       if (!kDebugMode) {
                  //         Get.snackbar(
                  //             'Danger', 'This feature is under development',
                  //             backgroundColor: Colors.red,
                  //             colorText: Colors.white);
                  //       } else {
                  //         Get.bottomSheet(
                  //             isDismissible: false,
                  //             enableDrag: false,
                  //             backgroundColor: AppColors.kWhite,
                  //             PopScope(
                  //               canPop: false,
                  //               child: Container(
                  //                 width: double.infinity,
                  //                 child: Column(
                  //                   crossAxisAlignment:
                  //                       CrossAxisAlignment.center,
                  //                   mainAxisAlignment: MainAxisAlignment.center,
                  //                   children: [
                  //                     Spacer(),
                  //                     Image.asset(
                  //                       'assets/account_setup/verification_success_tick.png',
                  //                       height: 80,
                  //                     ),
                  //                     SizedBox(
                  //                       height: 15,
                  //                     ),
                  //                     Text(
                  //                       'All Set!',
                  //                       style: FontSize.txt16_600,
                  //                     ),
                  //                     SizedBox(
                  //                       height: 30,
                  //                     ),
                  //                     Text(
                  //                       'Your profile is active now',
                  //                       style: FontSize.txt13_400
                  //                           .copyWith(color: AppColors.kGrey),
                  //                     ),
                  //                     Spacer(),
                  //                     Container(
                  //                       margin: EdgeInsets.symmetric(
                  //                           horizontal:
                  //                               Dimensions.PADDING_SIZE_16),
                  //                       child: CustomButtonGradient(
                  //                           onTap: () {
                  //                             Get.back();
                  //                           },
                  //                           text: 'Continue'),
                  //                     ),
                  //                     SizedBox(
                  //                       height: 13,
                  //                     )
                  //                   ],
                  //                 ),
                  //               ),
                  //             ));
                  //       }
                  //     },
                  //   ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
