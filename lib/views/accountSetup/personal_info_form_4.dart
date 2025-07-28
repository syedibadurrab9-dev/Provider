import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/utilities/customWidgets/customTextfield.dart';
import 'package:jothidam/utilities/debug.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../controllers/account_setup_controller.dart';
import '../../utilities/colorconstant.dart';
import '../../utilities/customWidgets/gradient_text.dart';
import '../../utilities/images.dart';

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
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.qualification, style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.qualificationController,
            keyboardType: TextInputType.name,
            hintText: AppLocalizations.of(context)!.qualification,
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
    final localizations = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.enterYoutubeLink, style: FontSize.txt14_600),
          const SizedBox(height: Dimensions.PADDING_SIZE_10),
          CustomTextField(
            controller: controller.youtubeController,
            keyboardType: TextInputType.name,
            hintText: AppLocalizations.of(context)!.enterLink,
            bgColor: AppColors.kWhite,
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsDropdown(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return GetBuilder<AccountSetupProviderController>(
      id: 'buildSkillsDropdown',
      builder: (controller) => DropdownButtonFormField<String>(
        hint: Text(
          localizations.skills,
          style: FontSize.txt14_600.copyWith(color: Colors.grey),
        ),
        focusNode: controller.yearDropFocus,
        value: controller.skills == '' ? 'Skill 1' : controller.skills,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
        items: ['Skill 1', 'Skill 2', 'Skill 3']
            .map((skill) => DropdownMenuItem(
                  value: skill,
                  child: Text(skill),
                ))
            .toList(),
        onChanged: (value) {
          if (value != null) {
            controller.skills = value;
          }
        },
        icon: SvgPicture.asset(ImagesSvg.downArrow),
      ),
    );
  }
}
