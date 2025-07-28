import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

class PendingVerificationScreen extends StatelessWidget {
  final String title;
  final String reason;
  const PendingVerificationScreen(
      {super.key, required this.title, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                height: Get.mediaQuery.size.height * 0.15,
              ),
              Image.asset(
                'assets/account_setup/pending_verification.gif',
                // Ensure you have this image in your assets
                height: 150,
              ),
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Text('Hello Astrologer', style: FontSize.txt24_600),
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Dimensions.PADDING_SIZE_10.spaceY,
              Text(
                title,
                style: FontSize.txt20_600,
              ),
              Dimensions.PADDING_SIZE_10.spaceY,
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: FontSize.txt16_400
                      .copyWith(color: AppColors.kGrey.withOpacity(0.9)),
                ),
              ),
              Spacer(),
              SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: CustomButtonGradient(
                      onTap: () async {
                        Get.dialog(DialogPopup(
                          addSpacing: false,
                          canCancel: true,
                          showHeader: false,
                          showProgressIndicator: true,
                          text: 'Closing App',
                        ));
                        await Future.delayed(const Duration(seconds: 3));
                        SystemNavigator.pop();
                      },
                      text: 'Close App')),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
