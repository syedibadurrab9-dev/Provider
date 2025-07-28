import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';

// ignore: must_be_immutable
class AudioCallButton extends StatelessWidget {
  final String imageName;
  bool isMuted;
  AudioCallButton({super.key, required this.imageName, this.isMuted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      height: 55,
      width: 55,
      decoration: BoxDecoration(
        color: imageName == 'Call' ? Colors.red : null,
        shape: BoxShape.circle,
        gradient: imageName != 'Call' && !isMuted
            ? const LinearGradient(
                colors: AppColors.kAppGradient,
                stops: [0, 1],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight)
            : isMuted
                ? const LinearGradient(colors: [Colors.grey, Colors.grey])
                : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Center(child: Image.asset('assets/call_buttons/$imageName.png')),
      ),
    );
  }
}
