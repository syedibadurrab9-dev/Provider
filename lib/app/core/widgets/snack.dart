import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';

class Snack {
  static void show(
          {IconData icon = Icons.info,
          required String title,
          required String message,
          Color bgColor = AppColors.kBlue,
          SnackPosition snackPosition = SnackPosition.BOTTOM,
          required bool persistant,
          Duration duration = const Duration(seconds: 5),
          bool showButton = false,
          Function? onPressed,
          String buttonText = 'View more'}) =>
      Get.snackbar(
        margin: const EdgeInsets.only(bottom: 15, left: 10, right: 10, top: 15),
        backgroundColor: bgColor,
        onTap: (snack) {
          if (onPressed != null) {
            onPressed();
          }
        },
        isDismissible: !persistant,
        duration: duration,
        forwardAnimationCurve: Curves.ease,
        reverseAnimationCurve: Curves.ease,
        titleText: Text(
          title,
          style: const TextStyle(
              color: AppColors.kWhite,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold),
        ),
        '',
        '',
        shouldIconPulse: true,
        snackPosition: snackPosition,
        messageText: Text(
          message,
          style: const TextStyle(
              color: AppColors.kWhite,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500),
        ),
        icon: Icon(
          icon,
          color: AppColors.kWhite,
        ),
        mainButton: showButton
            ? TextButton(
                onPressed: () {
                  if (onPressed != null) {
                    onPressed();
                  }
                },
                child: Text(
                  buttonText,
                  style: const TextStyle(
                      color: AppColors.kWhite,
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.bold),
                ))
            : null,
      );
}
