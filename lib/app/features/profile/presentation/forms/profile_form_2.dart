import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';

import '../controllers/profile_cotroller.dart';

class ProfileForm2 extends StatelessWidget {
  const ProfileForm2({super.key});

  @override
  Widget build(BuildContext context) {
    Widget buildDateOfBirthField(ProfileController controller) {
      return GetBuilder<ProfileController>(
          id: 'dob',
          builder: (_) {
            return CustomTextField(
              borderColor: AppColors.kTransparent,
              keyboardType: TextInputType.none,
              bgColor: AppColors.kWhite,
              hintText: 'ddmmyyyy'.tr,
              style: FontSize.txt12_400.copyWith(color: Colors.grey),
              suffixIcon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [SvgPicture.asset(ImagesSvg.calendar)],
              ),

              hintStyle:
                  FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
              readOnly: true,
              // Ensures the field is read-only
              controller: controller.txtDobCont,
            );
          });
    }

    Widget buildDropdown({
      required String hint,
      required int? value,
      required List<int> items,
      required FocusNode focusNode,
      required Function(int?) onChanged,
    }) {
      return DropdownButtonFormField<int>(
        hint: Text(
          value == null ? hint.tr : '$value ${hint.tr}',
          style: FontSize.txt14_600.copyWith(color: AppColors.kGraphite),
        ),
        focusNode: focusNode,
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
                  child: Text('$item'),
                ))
            .toList(),
        onChanged: onChanged,
        icon: SvgPicture.asset(ImagesSvg.downArrow),

        menuMaxHeight: 150, // Limits the menu height
      );
    }

    Widget buildExperienceFields(ProfileController controller) {
      return Row(
        children: [
          Expanded(
            child: buildDropdown(
              hint: 'years'.tr,
              value: controller.experienceYears == 0
                  ? null
                  : controller.experienceYears,
              items: List.generate(11, (index) => index),
              focusNode: controller.yearDropFocus,
              onChanged: (value) {
                controller.setExperienceYears(value!);
                controller.yearDropFocus.unfocus();
                FocusScope.of(context).requestFocus(controller.monthDropFocus);
              },
            ),
          ),
          // Dimensions.PADDING_SIZE_20.spaceX,
          // Expanded(
          //   child: buildDropdown(
          //     hint: 'months'.tr,
          //     value: controller.experienceMonths == 0
          //         ? null
          //         : controller.experienceMonths,
          //     items: List.generate(12, (index) => index),
          //     focusNode: controller.monthDropFocus,
          //     onChanged: (value) {
          //       controller.setExperienceMonths(value!);
          //       controller.monthDropFocus.unfocus();
          //       FocusScope.of(context)
          //           .requestFocus(controller.shortBiographyFocus);
          //     },
          //   ),
          // ),
        ],
      );
    }

    Widget buildShortBiographyField(ProfileController controller) {
      return CustomTextField(
        borderColor: AppColors.kTransparent,
        keyboardType: TextInputType.text,
        bgColor: AppColors.kWhite,
        hintText: 'shortBiography'.tr,
        style: FontSize.txt12_400,
        hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
        maxLength: 500,
        maxLines: 6,
        // textInputAction: TextInputAction.newline,
        controller: controller.txtShortBiographyCont,
        focusNode: controller.shortBiographyFocus,
        onFieldSubmitted: (value) {
          // controller.shortBiographyFocus.unfocus();
          // FocusScope.of(context).requestFocus(controller.addressFocus);
        },
      );
    }

    Widget buildAddressField(ProfileController controller) {
      return CustomTextField(
        borderColor: AppColors.kTransparent,
        hintText: 'address'.tr,
        keyboardType: TextInputType.text,
        bgColor: AppColors.kWhite,
        enabled: false,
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
          Text('dateOfBirth'.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<ProfileController>(
            id: 'buildDateOfBirthField',
            builder: (controller) => buildDateOfBirthField(controller),
          ),
          Dimensions.PADDING_SIZE_16.spaceY,
          Text('experience'.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<ProfileController>(
            id: 'buildExperienceFields',
            builder: (controller) => buildExperienceFields(controller),
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text('shortBiography'.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<ProfileController>(
            builder: (controller) => buildShortBiographyField(controller),
          ),
          Dimensions.PADDING_SIZE_20.spaceY,
          Text('address'.tr, style: FontSize.txt14_600),
          Dimensions.PADDING_SIZE_10.spaceY,
          GetBuilder<ProfileController>(
            builder: (controller) => buildAddressField(controller),
          ),
        ],
      ),
    );
  }
}
