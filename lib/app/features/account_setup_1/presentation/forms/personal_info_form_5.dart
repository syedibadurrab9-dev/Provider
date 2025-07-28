import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/screens/set_availability.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_check.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_radio.dart';

import '../../../../colorconstant.dart';
import '../controllers/account_setup_controller.dart';
import '../../../auth/presentation/widgets/gradient_text.dart';
import '../../../../fontsizes.dart';

class PersonalInfoForm5 extends StatefulWidget {
  const PersonalInfoForm5({super.key});

  @override
  _PersonalInfoForm5State createState() => _PersonalInfoForm5State();
}

class _PersonalInfoForm5State extends State<PersonalInfoForm5> {
  final AccountSetupProviderController controller = Get.find();

  bool isExpanded = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Languages Known', style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          Container(
            padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.kWhite,
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '- Select -',
                        style: FontSize.txt14_400
                            .copyWith(color: AppColors.kGraphite),
                      ),
                      Icon(isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded),
                    ],
                  ),
                ),
                if (isExpanded) Dimensions.PADDING_SIZE_16.spaceY,
                if (isExpanded) ...[
                  Column(
                    children: List.generate(controller.languagesKnown.length,
                        (index) {
                      return Column(
                        children: [
                          gradientCheck(controller.selectedLanguages[index],
                              () {
                            controller.selectedLanguages[index].value =
                                !controller.selectedLanguages[index].value;
                            if (controller.selectedLanguages[index].value) {
                              // Add selected language to the list
                              controller.selectedLanguagesKnown.add(
                                  LanguagesKnown(
                                      knownLanguage: controller
                                          .languagesKnown[index]
                                          .knownLanguage));
                            } else {
                              // Remove the unselected language by matching its name
                              controller.selectedLanguagesKnown.removeWhere(
                                  (lang) =>
                                      lang.knownLanguage ==
                                      controller
                                          .languagesKnown[index].knownLanguage);
                            }
                            // Call update() to refresh the UI if needed
                            controller.update(['setDayOption']);
                          },
                              controller.languagesKnown[index].knownLanguage ??
                                  ''),
                          if (index <
                              controller.languagesKnown.length -
                                  1) // Conditional divider
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                color: AppColors.kGrey.withOpacity(0.3),
                                height: 1,
                              ),
                            ),
                        ],
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          const Text('Availability', style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<AccountSetupProviderController>(
              id: 'setDayOption',
              builder: (_) {
                return InkWell(
                  onTap: () {
                    Get.to(() => const SetAvailabilityScreen());
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.PADDING_SIZE_16,
                        vertical: Dimensions.PADDING_SIZE_16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.kWhite,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Set Availability',
                          style: FontSize.txt14_400,
                        ),

                        SvgPicture.asset(ImagesSvg.arrowForward),
                        // _customRadioOption(
                        //   context: context,
                        //   title: 'Only on these days',
                        //   value: 0,
                        //   groupValue: controller.selectedDayOption.value,
                        //   onChanged: (int? value) {
                        //     if (value != null) {
                        //       controller.setDayOption(value);
                        //     }
                        //   },
                        //   trailing: _trailingWidget(context),
                        // ),
                      ],
                    ),
                  ),
                );
              }),
        ],
      ),
    );
  }

  Widget _customRadioOption({
    required BuildContext context,
    required String title,
    required int value,
    required int groupValue,
    required void Function(int?) onChanged,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          children: [
            GradientRadio<int>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              gradientColors: AppColors.kAppGradient,
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(title)),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _trailingWidget(BuildContext context) {
    return InkWell(
      onTap: () => Get.to(() => const SetAvailabilityScreen()),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GradientText(
            'Mon, Tue, ...',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            gradient: LinearGradient(
              colors: AppColors.kAppGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          Icon(Icons.arrow_forward_ios),
        ],
      ),
    );
  }
}
