import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleStr;
  final bool isBack;
  final bool isCenterTittle;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;
  final Color backgroundColor;
  final Color? titleColor;
  final TextStyle? titleStyle;

  const CustomAppBar(
      {super.key,
      Key? key1,
      required this.titleStr,
      this.isBack = true,
      this.actions,
      this.isCenterTittle = true,
      this.onBack,
      this.bottom,
      this.backgroundColor = AppColors.kOffWhite,
      this.titleColor,
      this.titleStyle});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      surfaceTintColor: backgroundColor,
      centerTitle: isCenterTittle,
      elevation: 0,
      titleSpacing: 0,
      leading: isBack
          ? IconButton(
              splashRadius: 25,
              onPressed: onBack ??
                  () {
                    Navigator.pop(context);
                  },
              icon: SvgPicture.asset(ImagesSvg.backArrow))
          : null,
      title: Text(
        titleStr,
        style: titleStyle ??
            FontSize.txt18_700
                .copyWith(color: titleColor ?? AppColors.kPrimary),
      ),
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
