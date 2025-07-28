import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../colorconstant.dart';
import '../dimensions.dart';
import '../fontsizes.dart';

class CustomButtonGradient extends StatelessWidget {
  final GestureTapCallback onTap;
  final double horizontal;
  final double vertical;
  final double radiusValue;
  final Color bgColor;
  final TextStyle style;
  final Color textColor;
  final Color borderColor;
  final bool isLoader;
  final String text;
  final bool hasIcon;
  final bool isSvg;
  final String icon;
  final FocusNode? focusNode;
  final BoxDecoration? decoration;
  const CustomButtonGradient({
    super.key,
    required this.onTap,
    this.horizontal = 12,
    this.vertical = 12,
    this.radiusValue = 12,
    this.bgColor = AppColors.kPrimary,
    this.textColor = AppColors.kWhite,
    this.style = FontSize.txt14_600,
    this.isLoader = false,
    this.borderColor = AppColors.kPrimary,
    required this.text,
    this.hasIcon = false,
    this.icon = "",
    this.focusNode,
    this.decoration,
    this.isSvg = false,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      focusNode: focusNode,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: AppColors.kAppGradient,
              stops: [0, 1],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Center(
          child: isLoader
              ? SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(color: textColor, strokeWidth: 1),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasIcon & isSvg) SvgPicture.asset(icon),
                    if (hasIcon & !isSvg)
                      Image.asset(
                        icon,
                      ),
                    if (hasIcon) Dimensions.PADDING_SIZE_5.spaceX,
                    Text(
                      text,
                      style: style.copyWith(color: textColor),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
