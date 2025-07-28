import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_check.dart';
import 'package:jothidam/app/config/images.dart';

import '../controllers/account_setup_controller.dart';
import '../../../../colorconstant.dart';
import '../widgets/customTextfield.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';

class PersonalInfoForm1 extends StatelessWidget {
  const PersonalInfoForm1({super.key, required this.controller});

  final AccountSetupProviderController controller;

  @override
  Widget build(BuildContext context) {
    Widget buildTextField({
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

    Widget buildPhoneNumberInput() {
      return Obx(() {
        return controller.isTrue.value
            ? Container(
                color: AppColors.kWhite,
                child: InternationalPhoneNumberInput(
                  countries: ['IN', 'LK'],
                  onInputChanged: (PhoneNumber number) {
                    if (!controller.initialNumber
                        .toString()
                        .contains('${number.dialCode}')) {
                      Get.focusScope?.unfocus();
                    }
                    controller.initialNumber = number;
                    controller.countryCode.value = number.dialCode.toString();
                    // debug(
                    //     'Updated country code: ${controller.countryCode.value}');
                  },
                  // onInputValidated: (bool value) => print(value),
                  selectorConfig: const SelectorConfig(
                    selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                    showFlags: true,
                    leadingPadding: 12,
                    useEmoji: true,
                  ),
                  ignoreBlank: false,
                  focusNode: controller.phoneFocus,
                  textStyle:
                      FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  initialValue: controller.initialNumber,
                  autoValidateMode: AutovalidateMode.disabled,
                  selectorTextStyle:
                      FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  textFieldController: controller.txtPhoneCont,
                  formatInput: true,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: true, decimal: true),
                  inputDecoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    hintText: 'Enter phone number',
                  ),
                  spaceBetweenSelectorAndTextField: 0,
                  // onFieldSubmitted: (String value) => print(value),
                ),
              )
            : const SizedBox.shrink();
      });
    }

    Widget buildCountryDropdown({
      required String hint,
      required String? value,
      required List<String> items,
      required Function(String?) onChanged,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select your country',
            style: FontSize.txt14_600,
            textAlign: TextAlign.start,
          ),
          Dimensions.PADDING_SIZE_8.spaceY,
          DropdownButtonFormField<String>(
            hint: Text(
              value ?? hint,
              style: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            value: value,
            items: items
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item,
                          style: FontSize.txt14_400
                              .copyWith(color: AppColors.kBlack)),
                    ))
                .toList(),
            onChanged: onChanged,
            icon: SvgPicture.asset(ImagesSvg.downArrow),
          ),
        ],
      );
    }

    Widget buildLanguageSelection() {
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
            gradientCheck(
                controller.isTamilSelected, controller.toggleTamil, 'Tamil'),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isEnglishSelected,
                controller.toggleEnglish, 'English'),
            const Spacer(),
          ],
        ),
      );
    }

    Widget buildServiceSelection() {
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
            gradientCheck(
                controller.isVideoSelected, controller.toggleVideo, 'Video'),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(
                controller.isVoiceSelected, controller.toggleVoice, 'Voice'),
            const Spacer(),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTextField(
            label: 'Name',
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
            hintText: 'Full Name',
            onSubmitted: (value) {
              controller.nameFocus.unfocus();
              FocusScope.of(context).requestFocus(controller.phoneFocus);
            },
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          buildPhoneNumberInput(),
          Dimensions.PADDING_SIZE_20.spaceY,
          GetBuilder<AccountSetupProviderController>(
            id: 'country',
            builder: (controller) {
              return buildCountryDropdown(
                hint: 'Tap to select',
                value: controller.selectedCountry,
                items: controller.countryList,
                onChanged: (value) {
                  controller.selectedCountry = value;
                  controller.update(['country']);
                },
              );
            },
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          const Text('Language', style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          buildLanguageSelection(),
          Dimensions.PADDING_SIZE_20.spaceY,
          const Text('Services', style: FontSize.txt18_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          buildServiceSelection(),
        ],
      ),
    );
  }
}
