import 'package:flutter/material.dart';

import '../colorconstant.dart';

class MyProgressBar extends StatelessWidget {
  final int totalSteps;
  final int completedSteps;
  final Color? backgroundColor;
  final Color? fillColor;
  final double? height;

  MyProgressBar({
    required this.totalSteps,
    required this.completedSteps,
    this.backgroundColor,
    this.fillColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate progress value (avoid recalculating during rebuilds)
    final double progress = completedSteps / totalSteps;

    return SizedBox(
      height: height ?? 8,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: progress),
        duration: const Duration(milliseconds: 300), // Adjust animation duration
        builder: (context, value, child) {
          return LinearProgressIndicator(
            backgroundColor: backgroundColor ?? AppColors.kPrimary,
            borderRadius: BorderRadius.circular(12),
            valueColor: AlwaysStoppedAnimation<Color>(fillColor ?? AppColors.kWhite),
            value: value,
          );
        },
      ),
    );
  }
}
