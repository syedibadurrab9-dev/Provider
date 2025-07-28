import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class FeatureUnderDevelopmentScreen extends StatelessWidget {
  final String? title;
  final String? subtitle;
  const FeatureUnderDevelopmentScreen({super.key, this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(
                'assets/png/dashboardBg.png',
              )),
        ),
        child: Center(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoadingAnimationWidget.waveDots(
                color: const Color.fromARGB(255, 0, 91, 165), size: 60),
            Text(
              title == null ? 'Under development ⚒️' : title!,
              style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w600,
                  fontSize: 18),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              subtitle == null ? 'Check back soon...' : subtitle!,
              style: const TextStyle(
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            SizedBox(
              width: 200,
              child: CustomButtonGradient(
                onTap: () {
                  Navigator.of(context).pop();
                },
                text: 'Back',
                vertical: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                      colors: AppColors.kDashboardGradient,
                      stops: [0, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                textColor: AppColors.kWhite,
              ),
            ),
          ],
        )),
      ),
    );
  }
}
