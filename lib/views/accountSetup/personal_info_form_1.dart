import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/controllers/auth_controller.dart';
import 'package:jothidam/utilities/debug.dart';
import 'package:jothidam/views/accountSetup/components/gradient_check.dart';

import '../../controllers/account_setup_controller.dart';
import '../../utilities/app_size.dart';
import '../../utilities/colorconstant.dart';
import '../../utilities/customWidgets/customTextfield.dart';
import '../../utilities/dimensions.dart';
import '../../utilities/fontsizes.dart';

class PersonalInfoForm1 extends StatelessWidget {
  PersonalInfoForm1({super.key, required this.controller});

  final AccountSetupProviderController controller;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    Widget _buildTextField({
      required String label,
      required TextEditingController controller,
      required FocusNode focusNode,
      required TextInputType keyboardType,
      required String hintText,
      required ValueChanged<String>? onChanged,
      required List<TextInputFormatter> inputFormatters,
      required void Function(String) onSubmitted,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_8.spaceY,
          CustomTextField(
            borderColor: AppColors.kTransparent,
            controller: controller,
            focusNode: focusNode,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            bgColor: AppColors.kWhite,
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
            onFieldSubmitted: onSubmitted,
            hintText: hintText,
            onChanged: onChanged,
          ),
          Dimensions.PADDING_SIZE_12.spaceY,
        ],
      );
    }

    Widget _buildPhoneNumberInput() {
      return Obx(() {
        return controller.isTrue.value
            ? Container(
                color: AppColors.kWhite,
                child: InternationalPhoneNumberInput(
                  onInputChanged: (PhoneNumber number) {
                    controller.countryCode.value = number.dialCode.toString();
                    debug('Updated country code: ${controller.countryCode.value}');
                  },
                  onInputValidated: (bool value) => print(value),
                  selectorConfig: const SelectorConfig(
                    selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                    showFlags: true,
                    leadingPadding: 12,
                    useEmoji: true,
                  ),
                  ignoreBlank: false,
                  focusNode: controller.phoneFocus,
                  textStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  initialValue: PhoneNumber(isoCode: 'IN'),
                  autoValidateMode: AutovalidateMode.disabled,
                  selectorTextStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  textFieldController: controller.txtPhoneCont,
                  formatInput: true,
                  keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                  inputDecoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    hintText: localizations.enterMobileNumber,
                  ),
                  spaceBetweenSelectorAndTextField: 0,
                  onFieldSubmitted: (String value) => print(value),
                ),
              )
            : SizedBox.shrink();
      });
    }

    Widget _buildLanguageSelection() {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.FONT_SIZE_14),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isTamilSelected, controller.toggleTamil, 'Tamil'),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isEnglishSelected, controller.toggleEnglish, 'English'),
            const Spacer(),
          ],
        ),
      );
    }

    Widget _buildServiceSelection() {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.FONT_SIZE_14),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isVideoSelected, controller.toggleVideo, 'Video'),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isVoiceSelected, controller.toggleVoice, 'Voice'),
            const Spacer(),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: localizations.name,
            controller: controller.txtNameCont,
            focusNode: controller.nameFocus,
            onChanged: (value) {
              controller.userModel.name = value;
              controller.update(['textName']);
            },
            keyboardType: TextInputType.name,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(r'[a-zA-Z\s]')), // Allow only letters and spaces
            ],
            hintText: AppLocalizations.of(context)!.fullName,
            onSubmitted: (value) {
              controller.nameFocus.unfocus();
              FocusScope.of(context).requestFocus(controller.phoneFocus);
            },
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          _buildPhoneNumberInput(),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text(localizations.language, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          _buildLanguageSelection(),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text(localizations.typeofService, style: FontSize.txt18_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          _buildServiceSelection(),
        ],
      ),
    );
  }
}
