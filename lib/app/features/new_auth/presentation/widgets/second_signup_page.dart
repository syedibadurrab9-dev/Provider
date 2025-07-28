import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_auth_controller.dart';

class SecondSignupPage extends StatelessWidget {
  final NewAuthController newAuthController;
  const SecondSignupPage({super.key, required this.newAuthController});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Center(
        child: Container(
          // height: MediaQuery.of(context).size.height * 0.7,
          width: MediaQuery.of(context).size.width * 0.95,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40,
                ),
                Flexible(
                  child: Text(
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    'We have sent you an OTP (One Time Password)',
                    style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Flexible(
                  child: Text(
                    maxLines: 4,
                    textAlign: TextAlign.center,
                    'ℹ️ Open your mail app and enter the OTP here, if you did\'nt receive it, verify that you have entered the correct email address or tap on resend code button.',
                    style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w500),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                // Text('Email', style: FontSize.txt14_600),
                // Dimensions.PADDING_SIZE_10.spaceY,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      enabled: true,
                      controller: newAuthController.otpController,
                      borderColor: AppColors.kTransparent,
                      keyboardType: TextInputType.phone,
                      hintStyle: FontSize.txt12_400
                          .copyWith(color: AppColors.kGraphite),
                      bgColor: AppColors.kWhite,
                      style: FontSize.txt12_400,
                      hintText: 'Enter OTP here',
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                          onPressed: () {
                            newAuthController.resendCode();
                          },
                          child: Text(
                            'Resend Code?',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppColors.kBlue,
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w600),
                          )),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: SizedBox(
                        height: newAuthController
                                .fieldValidationMessage.value.isEmpty
                            ? 0
                            : 20,
                        width: newAuthController
                                .fieldValidationMessage.value.isEmpty
                            ? 0
                            : null,
                        child: Text(
                          newAuthController.fieldValidationMessage.value,
                          style: TextStyle(
                              fontSize: 15,
                              fontFamily: 'Montserrat',
                              color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(
                  height: 20,
                ),
                if (!newAuthController.isLoading.value)
                  IconButton(
                      style: ButtonStyle(
                          backgroundColor:
                              WidgetStatePropertyAll(AppColors.kWhite)),
                      onPressed: () {
                        bool isOtpValid = newAuthController
                            .validateOtp(newAuthController.otpController.text);
                        if (isOtpValid) {
                          newAuthController.verifyCode();
                        }
                      },
                      icon: Icon(
                        CupertinoIcons.arrow_right,
                        color: AppColors.kBlue,
                      )),

                if (newAuthController.isLoading.value)
                  CircularProgressIndicator(
                    color: AppColors.kBlue,
                    strokeCap: StrokeCap.round,
                    strokeAlign: -3,
                  ),
                SizedBox(
                  height: 40,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
