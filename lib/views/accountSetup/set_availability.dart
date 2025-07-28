import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
import 'package:jothidam/utilities/debug.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:jothidam/utilities/scaffold_messenger.dart';

import '../../controllers/account_setup_controller.dart';
import '../../data/model/user_model.dart';
import '../../data/model/availability_model.dart';
import '../../utilities/customWidgets/customButtonGradient.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'components/avalaibility_card.dart';

class SetAvailabilityScreen extends StatelessWidget {
  SetAvailabilityScreen({super.key});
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
                  context.pop();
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
                  vertical: Dimensions.PADDING_SIZE_16, horizontal: Dimensions.PADDING_SIZE_16),
              child: CustomButtonGradient(
                onTap: () {
                  controller.userModel.availabilities = controller.availabilityList;
                  debug(controller.userModel.availabilities);
                  context.pop();
                },
                text: AppLocalizations.of(context)!.save,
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
