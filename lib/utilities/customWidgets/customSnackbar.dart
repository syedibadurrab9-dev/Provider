import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/utilities/colorconstant.dart';

import '../../../utilities/dimensions.dart';

import 'package:flutter/material.dart';

void showCustomSnackBar({
  required BuildContext context,
  required String text,
  Color backgroundColor = AppColors.kRed,
  TextStyle? textStyle,
  SnackBarAction? action,
  Duration duration = const Duration(milliseconds: 1000),
  double elevation = 6.0,
  ShapeBorder? shape,
  EdgeInsetsGeometry? margin,
  EdgeInsetsGeometry? padding,
  SnackBarBehavior behavior = SnackBarBehavior.fixed,
  double? width,
  Animation<double>? animation,
}) {
  final snackBar = SnackBar(
    content: Text(
      text,
      style: textStyle ?? const TextStyle(color: Colors.white),
    ),
    backgroundColor: backgroundColor,
    action: action,
    duration: duration,
    elevation: elevation,
    shape: shape,
    margin: margin,
    padding: padding,
    behavior: behavior,
    width: width,
    animation: animation,
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
