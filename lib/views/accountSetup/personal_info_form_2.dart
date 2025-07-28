import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/controllers/account_setup_controller.dart';
import 'package:jothidam/utilities/app_size.dart';
import 'package:jothidam/utilities/customWidgets/customTextfield.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/images.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PersonalInfoForm2 extends StatelessWidget {
  const PersonalInfoForm2({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    Widget _buildDateOfBirthField(AccountSetupProviderController controller) {
      return CustomTextField(
        borderColor: AppColors.kTransparent,
        keyboardType: TextInputType.none,
        bgColor: AppColors.kWhite,
        hintText: 'DD/MM/YYYY',
        style: FontSize.txt12_400,
        suffixIcon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [SvgPicture.asset(ImagesSvg.calendar)],
        ),
        hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
        onTap: () async {
          DateTime now = DateTime.now();

          // Subtract 18 years from the current date to set the initial date and last date
          DateTime lastDate = DateTime(now.year - 18, now.month, now.day);
          DateTime initialDate = lastDate;

          // Set the first date to January 1, 1900
          DateTime firstDate = DateTime(1900, 1, 1);

          DateTime? date = await showDatePicker(
            context: context,
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: lastDate,
          );

          if (date != null) {
            // Format the selected date and set it to the controller
            controller.setDateOfBirth(date.toLocal().toString().split(' ')[0]);
            controller.dateOfBirthFocus.unfocus();
            FocusScope.of(context).requestFocus(controller.yearDropFocus);
          }
        },
        readOnly: true,
        controller: controller.txtDobCont,
      );
    }

    Widget _buildDropdown({
      required String hint,
      required int? value,
      required List<int> items,
      required FocusNode focusNode,
      required Function(int?) onChanged,
    }) {
      return DropdownButtonFormField<int>(
        hint: Text(
          value == null ? hint : '$value $hint',
          style: FontSize.txt14_600.copyWith(color: AppColors.kGraphite),
        ),
        focusNode: focusNode,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                  child: Text('$item'),
                ))
            .toList(),
        onChanged: onChanged,
        icon: SvgPicture.asset(ImagesSvg.downArrow),

        menuMaxHeight: 150, // Limits the menu height
      );
    }

    Widget _buildExperienceFields(AccountSetupProviderController controller) {
      return Row(
        children: [
          Expanded(
            child: _buildDropdown(
              hint: localizations.years,
              value: controller.experienceYears == 0 ? null : controller.experienceYears,
              items: List.generate(41, (index) => index),
              focusNode: controller.yearDropFocus,
              onChanged: (value) {
                controller.setExperienceYears(value!);
                controller.yearDropFocus.unfocus();
                FocusScope.of(context).requestFocus(controller.monthDropFocus);
              },
            ),
          ),
          Dimensions.PADDING_SIZE_20.spaceX,
          Expanded(
            child: _buildDropdown(
              hint: localizations.months,
              value: controller.experienceMonths == 0 ? null : controller.experienceMonths,
              items: List.generate(12, (index) => index),
              focusNode: controller.monthDropFocus,
              onChanged: (value) {
                controller.setExperienceMonths(value!);
                controller.monthDropFocus.unfocus();
                FocusScope.of(context).requestFocus(controller.shortBiographyFocus);
              },
            ),
          ),
        ],
      );
    }

    Widget _buildShortBiographyField(AccountSetupProviderController controller) {
      return CustomTextField(
        borderColor: AppColors.kTransparent,
        keyboardType: TextInputType.text,
        bgColor: AppColors.kWhite,
        hintText: localizations.writeShortBiography,
        style: FontSize.txt12_400,
        hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
        maxLength: 500,
        maxLines: 6,
        controller: controller.txtShortBiographyCont,
        onFieldSubmitted: (value) {
          controller.shortBiographyFocus.unfocus();
          FocusScope.of(context).requestFocus(controller.addressFocus);
        },
      );
    }

    Widget _buildAddressField(AccountSetupProviderController controller) {
      return CustomTextField(
        borderColor: AppColors.kTransparent,
        hintText: localizations.address,
        keyboardType: TextInputType.text,
        bgColor: AppColors.kWhite,
        controller: controller.txtAddressCont,
        focusNode: controller.addressFocus,
        style: FontSize.txt12_400,
        hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.dOB, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<AccountSetupProviderController>(
            id: 'buildDateOfBirthField',
            builder: (controller) => _buildDateOfBirthField(controller),
          ),
          Dimensions.PADDING_SIZE_16.spaceY,
          Text(localizations.experience, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<AccountSetupProviderController>(
            id: 'buildExperienceFields',
            builder: (controller) => _buildExperienceFields(controller),
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text(localizations.shortBiography, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<AccountSetupProviderController>(
            builder: (controller) => _buildShortBiographyField(controller),
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text(localizations.address, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<AccountSetupProviderController>(
            builder: (controller) => _buildAddressField(controller),
          ),
        ],
      ),
    );
  }
}
