import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/features/app_intro/presentation/controller/splash_screen_controller.dart';
import 'package:lottie/lottie.dart';

class NoInternetDialog extends StatelessWidget {
  Function getData;
  NoInternetDialog({super.key, required this.getData});

  @override
  Widget build(BuildContext context) {
    final splashController = Get.find<SplashScreenController>();
    Size md = MediaQuery.of(context).size;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
            child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(15)),
            margin: EdgeInsets.symmetric(horizontal: md.width * 0.03),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Lottie.asset('assets/lottie/no_internet.json', height: 140),
                const Text(
                  'No Internet Connection',
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                const SizedBox(
                  height: 20,
                ),
                const Text(
                  'It seems like your device has no internet connection.',
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w500,
                      fontSize: 14),
                ),
                const SizedBox(
                  height: 40,
                ),
                SizedBox(
                    width: md.width * 0.5,
                    child: CustomButtonGradient(
                        onTap: () {
                          Get.back();
                          splashController.checkInternetConnectivity(getData);
                          splashController.statusText.value =
                              'Checking Connection';
                        },
                        text: 'Retry'))
              ],
            ),
          ),
        )),
      ),
    );
  }
}
