import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/gradient_check.dart';

import '../controllers/profile_cotroller.dart';
import '../../../../colorconstant.dart';
import '../../../account_setup_1/presentation/widgets/customTextfield.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';

class ProfileForm1 extends StatelessWidget {
  ProfileForm1({super.key});

  final ProfileController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    Widget buildTextField({
      required String label,
      required TextEditingController controller,
      required FocusNode focusNode,
      required TextInputType keyboardType,
      required String hintText,
      required ValueChanged<String>? onChanged,
      bool enabled = true,
      required List<TextInputFormatter> inputFormatters,
      required void Function(String) onSubmitted,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_8.spaceY,
          CustomTextField(
            borderColor: AppColors.kTransparent,
            controller: controller,
            style: FontSize.txt15_500.copyWith(color: Colors.grey),
            focusNode: focusNode,
            enabled: enabled,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            bgColor: AppColors.kWhite,
            hintStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
            onFieldSubmitted: onSubmitted,
            hintText: hintText.tr,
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
                  countries: const ['IN', 'LK'],
                  initialValue: PhoneNumber(
                      dialCode: controller.countryCode.value,
                      isoCode: controller.isoCode),
                  onInputChanged: (PhoneNumber number) {
                    controller.countryCode.value = number.dialCode.toString();
                    // debug('Updated country code: ${controller.countryCode}');
                  },

                  // onInputValidated: (bool value) => debugPrint('$value'),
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
                  // initialValue: PhoneNumber(
                  //   dialCode: controller.countryCode,
                  // ),

                  autoValidateMode: AutovalidateMode.disabled,
                  selectorTextStyle:
                      FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                  textFieldController: controller.txtPhoneCont,
                  formatInput: false,

                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: false, signed: false),

                  inputDecoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    hintText: 'phoneNumber'.tr,
                  ),
                  spaceBetweenSelectorAndTextField: 0,
                  // onInputValidated: (value) {
                  //   controller.isPhoneNumberValid = value;
                  // },
                  // onFieldSubmitted: (String value) => print(value),
                ),
              )
            : const SizedBox.shrink();
      });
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
                controller.isTamilSelected, controller.toggleTamil, 'tamil'.tr),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(controller.isEnglishSelected,
                controller.toggleEnglish, 'english'.tr),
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
                controller.isVideoSelected, controller.toggleVideo, 'video'.tr),
            Dimensions.PADDING_SIZE_10.spaceX,
            gradientCheck(
                controller.isVoiceSelected, controller.toggleVoice, 'voice'.tr),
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
            label: 'name'.tr,
            controller: controller.txtNameCont,
            focusNode: controller.nameFocus,
            enabled: false,
            onChanged: (value) {
              controller.userModel.name = value;
              controller.update(['textName']);
            },
            keyboardType: TextInputType.name,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(r'[a-zA-Z\s]')), // Allow only letters and spaces
            ],
            hintText: 'fullName'.tr,
            onSubmitted: (value) {
              controller.nameFocus.unfocus();
              FocusScope.of(context).requestFocus(controller.phoneFocus);
            },
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          buildPhoneNumberInput(),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text('language'.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          buildLanguageSelection(),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text('typeOfService'.tr, style: FontSize.txt18_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          buildServiceSelection(),
        ],
      ),
    );
  }
}
