import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/skills.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/repo/account_setup_repo.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_check.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';

import '../controllers/account_setup_controller.dart';
import '../../../../colorconstant.dart';
import '../../../../images.dart';

class PersonalInfoForm4 extends StatelessWidget {
  PersonalInfoForm4({super.key});

  final AccountSetupProviderController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQualificationTextField(context),
          Dimensions.PADDING_SIZE_16.spaceY,
          _buildSkillsDropdown(context),
          Dimensions.PADDING_SIZE_16.spaceY,
          _buildYoutubeText(context),
        ],
      ),
    );
  }

  Widget _buildQualificationTextField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Qualification', style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.qualificationController,
            keyboardType: TextInputType.name,
            hintText: 'Qualification',
            bgColor: AppColors.kWhite,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(r'[a-zA-Z\s]')), // Allow only letters and spaces
            ],
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
          ),
        ],
      ),
    );
  }

  Widget _buildYoutubeText(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Youtube link', style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.youtubeController,
            keyboardType: TextInputType.url,
            hintText: 'www.youtube.com/',
            bgColor: AppColors.kWhite,
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsDropdown(
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Skill', style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          GestureDetector(
            onTap: () {
              //gradientCheck(true.obs, () {}, 'Video'),
              //Text(skills[index].name)
              Get.bottomSheet(
                isDismissible: true,
                enableDrag: true,
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  // height: Get.mediaQuery.size.height * 0.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Select your skills',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).pop();
                              },
                              child: Container(
                                height: 25,
                                width: 25,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        width: 2, color: Colors.black)),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Image.asset('assets/png/cross.png'),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Divider(
                        indent: 10,
                        endIndent: 10,
                        thickness: 2,
                        color: Colors.grey.withOpacity(0.5),
                      ),
                      Flexible(
                        child: ListView.builder(
                          itemCount: Get.find<AccountSetupProviderController>()
                              .skills
                              .length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      GetBuilder<
                                          AccountSetupProviderController>(
                                        init: AccountSetupProviderController(),
                                        id: 'skillsSheet',
                                        builder: (controller) {
                                          return gradientCheck(
                                              controller.skills[index]
                                                          .isSelected !=
                                                      true
                                                  ? false.obs
                                                  : true.obs,
                                              () => controller
                                                  .updateSelectedSkill(index),
                                              controller.skills[index].name);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: 30, vertical: 15),
                          child: CustomButtonGradient(
                              onTap: () {
                                Get.back();
                                Get.find<AccountSetupProviderController>()
                                    .update(['buildSkillsDropdown']);
                                Get.focusScope?.unfocus();
                              },
                              text: 'Done')),
                    ],
                  ),
                ),
              );
            },
            child: GetBuilder<AccountSetupProviderController>(
              id: 'buildSkillsDropdown',
              builder: (controller) => DropdownButtonFormField<String>(
                hint: Text(
                  controller.skills
                          .where((skill) => skill.isSelected == true)
                          .isEmpty
                      ? 'Tap to show'
                      : controller.skills
                              .where((skill) => skill.isSelected == true)
                              .first
                              .name +
                          (controller.skills
                                      .where(
                                          (skill) => skill.isSelected == true)
                                      .length >
                                  1
                              ? ' and ${controller.skills.where((skill) => skill.isSelected == true).length - 1} more'
                              : ''),
                  style: FontSize.txt14_600.copyWith(color: Colors.grey),
                ),
                focusNode: controller.yearDropFocus,
                value: null,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: Get.find<AccountSetupRepo>()
                    .gotSkills
                    .map((e) => DropdownMenuItem(
                          value: e.name,
                          child: Text(e.name),
                        ))
                    .toList(),
                // onChanged: (value) {
                //   if (value != null) {
                //     controller.skills = value;
                //   }
                // },
                onChanged: null,
                icon: SvgPicture.asset(ImagesSvg.downArrow),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
