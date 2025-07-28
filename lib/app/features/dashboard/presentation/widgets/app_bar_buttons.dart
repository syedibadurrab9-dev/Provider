import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppBarButtons extends StatelessWidget {
  const AppBarButtons({
    super.key,
    this.imagePath,
    this.onTap,
    this.margin,
  });

  final String? imagePath;
  final Function? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: GestureDetector(
        onTap: () {
          onTap?.call();
        },
        child: Container(
            margin: margin,
            height: 45,
            width: 45,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: SvgPicture.asset(imagePath ?? '')),
      ),
    );
  }
}
