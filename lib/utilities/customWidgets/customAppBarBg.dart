import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/images.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBackPressed;

  const CustomHeader({
    super.key,
    required this.title,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.0,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.PADDING_SIZE_8,
          vertical: Dimensions.PADDING_SIZE_10), // Adjust the height as needed
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(ImagesPng.appBarBg), // Replace with your actual image asset
          fit: BoxFit.cover,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Flexible(
            flex: 1,
            child: IconButton(
              icon: SvgPicture.asset(ImagesSvg.backArrow, color: Colors.white),
              onPressed: onBackPressed ??
                  () {
                    context.pop();
                  },
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              alignment: Alignment.bottomCenter,
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20.0, // Adjust the font size as needed
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Flexible(flex: 1, child: Container()),
        ],
      ),
    );
  }
}
