import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/controllers/profile_cotroller.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/images.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/views/dashboard/component/toggle_button.dart';

import '../../../controllers/manage_availability_controller.dart';
import '../../../controllers/my_meetings_controller.dart';
import '../../../utilities/colorconstant.dart';
import '../../../utilities/fontsizes.dart';
import '../../../controllers/dashboard_controller.dart';

class DrawerScreen extends StatelessWidget {
  const DrawerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      init: DashboardController(), // Initialize the controller
      builder: (controller) {
        return Container(
          width: MediaQuery.of(context).size.width,
          // Drawer background width to full screen
          padding: const EdgeInsets.only(top: Dimensions.PADDING_SIZE_10),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImagesPng.dashboardBg), // Path to your background image
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Info Section
                GetBuilder<DashboardController>(
                  id: 'userInfo', // Updates when the user model is fetched
                  builder: (controller) {
                    return Container(
                      padding: const EdgeInsets.only(left: Dimensions.PADDING_SIZE_16),
                      child: Row(
                        children: [
                          CachedNetworkImage(
                            imageUrl: controller.userModel.profilePictureUrl ?? '',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const CircleAvatar(
                              backgroundColor: Colors.transparent,
                              radius: 25,
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) => const CircleAvatar(
                              radius: 25,
                              backgroundImage: AssetImage(ImagesPng.profilePlaceholder),
                            ),
                            imageBuilder: (context, imageProvider) => CircleAvatar(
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
                                controller.userModel.name ?? 'Name here',
                                style: FontSize.txt16_600.copyWith(color: AppColors.kWhite),
                              ),
                              Dimensions.PADDING_SIZE_16.spaceY,
                              Text(
                                controller.userModel.email ?? 'Email here',
                                softWrap: true,
                                style: FontSize.txt16_600.copyWith(color: AppColors.kWhite),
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
                    AppLocalizations.of(context)!.myMeetings,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    context.push(RouteConstant.myMeetings);
                    // MyMeetingsController cont = Get.find();
                    // cont.initializedData();
                  },
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.updateProfile,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    ProfileController cont = Get.find();
                    cont.initializeData();
                    context.push(RouteConstant.manageProfile);
                  },
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.updateAvailability,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    final ManageAvailabilityController controller = Get.find();
                    controller.getData();
                    // context.push(RouteConstant.manageAvailability);
                    context.push(RouteConstant.videoStreamScreen);
                  },
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.callHistory,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    context.push(RouteConstant.receivingCall);
                  },
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.earnings,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    context.push(RouteConstant.callHistory);
                  },
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.settings,
                    style: FontSize.txt14_600.copyWith(color: AppColors.kWhite),
                  ),
                  onTap: () {
                    context.push(RouteConstant.callScreen);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
