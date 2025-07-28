import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';

// ignore: must_be_immutable
class VideoCallButton extends StatelessWidget {
  final String imageName;
  bool isDisabled;
  VoidCallback? onPressed;
  VideoCallButton(
      {super.key,
      required this.imageName,
      this.isDisabled = false,
      this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 13),
      height: 55,
      width: 55,
      decoration: BoxDecoration(
        color: imageName == 'Call'
            ? Colors.red
            : isDisabled
                ? Colors.grey
                : null,
        shape: BoxShape.circle,
        gradient: !isDisabled && imageName != 'Call'
            ? const LinearGradient(
                colors: AppColors.kAppGradient,
                stops: [0, 1],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Center(child: Image.asset('assets/call_buttons/$imageName.png')),
      ),
    );
  }
}
