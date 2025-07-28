import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';

// ignore: must_be_immutable
class OngoingCallMessagePopup extends StatelessWidget {
  final String text;
  final double height;
  final double width;
  final String? iconPath;
  String fontFamily;
  double fontSize;

  OngoingCallMessagePopup(
      {super.key,
      required this.text,
      this.height = 34,
      this.fontFamily = 'Montserrat-SemiBold',
      this.width = 159,
      this.fontSize = 12,
      this.iconPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      width: 159,
      decoration: BoxDecoration(
          color: Colors.black, borderRadius: BorderRadius.circular(70)),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconPath != null)
              Container(
                  margin: const EdgeInsets.only(right: 11.5),
                  child: Image.asset(height: 18, width: 18, iconPath!)),
            Text(
              text,
              style: TextStyle(
                  fontSize: fontSize,
                  color: AppColors.kOffWhite,
                  fontWeight: FontWeight.w600,
                  fontFamily: fontFamily),
            ),
          ],
        ),
      ),
    );
  }
}
