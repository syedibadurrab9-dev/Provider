import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../config/colorconstant.dart';
import '../../config/dimensions.dart';
import '../../config/fontsizes.dart';

class CustomButtonGradient extends StatelessWidget {
  bool isDisabled;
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
  final bool? isHowllowBox;

  CustomButtonGradient({
    super.key,
    required this.onTap,
    this.horizontal = 12,
    this.vertical = 12,
    this.radiusValue = 12,
    this.isDisabled = false,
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
    this.isHowllowBox = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
        decoration: !isHowllowBox!
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: !isDisabled
                    ? LinearGradient(
                        colors: AppColors.kAppGradient,
                        stops: [0, 1],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight)
                    : LinearGradient(
                        colors: [Colors.grey, Colors.grey],
                        stops: [0, 1],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
              )
            : BoxDecoration(
                border: Border.all(color: Color.fromRGBO(51, 51, 153, 1)),
                borderRadius: BorderRadius.circular(24),
              ),
        child: Center(
          child: isLoader
              ? SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(
                      color: textColor, strokeWidth: 1),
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
                      style: style.copyWith(
                          color: !isHowllowBox!
                              ? textColor
                              : Color.fromRGBO(51, 51, 153, 1)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
