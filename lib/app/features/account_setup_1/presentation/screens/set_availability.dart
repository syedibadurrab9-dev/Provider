import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/dimensions.dart';

import '../controllers/account_setup_controller.dart';
import '../../../../../core/widgets/customButtonGradient.dart';
import '../widgets/avalaibility_card.dart';

class SetAvailabilityScreen extends StatelessWidget {
  const SetAvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<AccountSetupProviderController>(
        id: 'AvailabilityDayCard',
        builder: (controller) {
          return Column(
            children: [
              CustomHeader(
                title: 'Set-up Availability',
                onBackPressed: () {
                  Get.back();
                },
              ),
              Expanded(
                child: ListView(
                  children: controller.availabilityList.map((availability) {
                    return AvailabilityDayCard(
                      availability: availability,
                      controller: controller,
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GetBuilder<AccountSetupProviderController>(builder: (controller) {
            return Container(
              padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.PADDING_SIZE_16,
                  horizontal: Dimensions.PADDING_SIZE_16),
              child: CustomButtonGradient(
                onTap: () {
                  controller.userModel.availabilities =
                      controller.availabilityList;
                  // debug(controller.userModel.availabilities);
                  Get.back();
                },
                text: 'Save',
                vertical: 15,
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
            );
          }),
        ],
      ),
    );
  }
}
