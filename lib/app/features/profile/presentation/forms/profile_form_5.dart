import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_check.dart';

import '../controllers/profile_cotroller.dart';
import '../../../../colorconstant.dart';
import '../../../../fontsizes.dart';

class ProfileForm5 extends StatefulWidget {
  const ProfileForm5({super.key});

  @override
  _ProfileForm5State createState() => _ProfileForm5State();
}

class _ProfileForm5State extends State<ProfileForm5> {
  final ProfileController controller = Get.find();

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
          Text('languagesKnown'.tr, style: FontSize.txt14_600),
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
                        'select'.tr,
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
        ],
      ),
    );
  }
}
