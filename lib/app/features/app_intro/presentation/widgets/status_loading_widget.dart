import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class StatusLoadingWidget extends StatelessWidget {
  String message;
  StatusLoadingWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              message,
              style: const TextStyle(
                  color: AppColors.kOffWhite,
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w500,
                  fontSize: 15),
            ),
            const SizedBox(
              width: 15,
            ),
            LoadingAnimationWidget.hexagonDots(
                color: AppColors.kOffWhite, size: 20),
          ],
        ),
      ),
    );
  }
}
