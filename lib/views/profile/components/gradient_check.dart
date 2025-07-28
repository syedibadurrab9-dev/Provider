import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utilities/colorconstant.dart';
import '../../../utilities/dimensions.dart';
import '../../../utilities/fontsizes.dart';

Widget gradientCheck(RxBool isChecked, GestureTapCallback onTap, String text) {
  return Obx(
    () {
      return InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: !isChecked.value
                      ? [AppColors.kWhite, AppColors.kWhite]
                      : AppColors.kAppGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isChecked.value ? AppColors.kTransparent : AppColors.kGrey,
                ),
              ),
              child: isChecked.value
                  ? const Icon(Icons.check, size: 20, color: Colors.white)
                  : const SizedBox.shrink(),
            ),
            Dimensions.PADDING_SIZE_8.spaceX,
            Text(text, style: FontSize.txt14_400),
          ],
        ),
      );
    },
  );
}
