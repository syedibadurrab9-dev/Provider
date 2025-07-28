import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../../../../config/colorconstant.dart';
import '../../../../config/dimensions.dart';
import '../../../../config/fontsizes.dart';

class LanguageToggleButton extends StatelessWidget {
  final DashboardController controller;

  const LanguageToggleButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        height: 50,
        width: 200,
        margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.PADDING_SIZE_16,
          vertical: Dimensions.PADDING_SIZE_10,
        ),
        decoration: BoxDecoration(
          color: AppColors.kWhite.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            // Animated Button
            AnimatedAlign(
              alignment: controller.isEnglishSelected.value
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                width: 100,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            // Options for English and Tamil
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // English Option
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      controller.changeLanguage('en', 'US');
                    },
                    child: Center(
                      child: Text(
                        "English",
                        style: FontSize.txt12_600.copyWith(
                          color: !controller.isEnglishSelected.value
                              ? AppColors.kWhite
                              : AppColors.kBlack,
                        ),
                      ),
                    ),
                  ),
                ),
                // Tamil Option
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      controller.changeLanguage('ta', 'IN');
                    },
                    child: Center(
                      child: Text(
                        "தமிழ்", // Tamil text
                        style: FontSize.txt12_600.copyWith(
                          color: controller.isEnglishSelected.value
                              ? AppColors.kWhite
                              : AppColors.kBlack,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
