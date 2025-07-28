import 'dart:developer';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/customButton.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_signup_controller.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class ImprovedSignupScreen extends StatelessWidget {
  const ImprovedSignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      id: 'signupScreen',
      init: NewSignupController(),
      builder: (signupController) {
        return Scaffold(
          body: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Stack(
              children: [
                Container(
                  height: AppSizes.screenHeight * 0.65,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(ImagesPng.loginHead),
                        fit: BoxFit.cover),
                    gradient: LinearGradient(
                      colors: AppColors.kAppGradient,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Center(
                    child: SafeArea(
                      child: Column(
                        children: [
                          const Spacer(flex: 2),
                          Image.asset(
                            ImagesPng.loginLogo,
                            scale: 2,
                          ),
                          Dimensions.PADDING_SIZE_24.spaceY,
                          Text('Welcome',
                              style: FontSize.txt18_600
                                  .copyWith(color: AppColors.kWhite)),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Please sign up to continue with the app',
                                  style: FontSize.txt12_500
                                      .copyWith(color: AppColors.kWhite)),
                              // if (signupController.isLoading)
                              //   CircularProgressIndicator(
                              //     color: Colors.white,
                              //     strokeCap: StrokeCap.round,
                              //     strokeAlign: -12,
                              //     strokeWidth: 2,
                              //   ),
                              // if (!signupController.isLoading)
                              //   SizedBox(
                              //     height: 20,
                              //     child: Image.asset(
                              //       'assets/icons/azure.png',
                              //       fit: BoxFit.fitHeight,
                              //     ),
                              //   ),
                            ],
                          ),
                          const Spacer(flex: 8),
                        ],
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(40)),
                    child: Container(
                      // height: AppSizes.screenHeight * 0.7,
                      color: AppColors.kWhite,
                      child: SingleChildScrollView(
                        child: Padding(
                          padding:
                              const EdgeInsets.all(Dimensions.PADDING_SIZE_16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Dimensions.PADDING_SIZE_15.spaceY,
                              const Text('Email', style: FontSize.txt14_600),
                              Dimensions.PADDING_SIZE_10.spaceY,
                              CustomTextField(
                                enabled: signupController.isSignupPageLoaded ||
                                        !signupController.isErrorOccured
                                    ? true
                                    : false,
                                controller: signupController.emailController,
                                borderColor: AppColors.kTransparent,
                                keyboardType: TextInputType.emailAddress,
                                hintStyle: FontSize.txt12_400
                                    .copyWith(color: AppColors.kGraphite),
                                onChanged: (value) {
                                  signupController.emailController.text = value;
                                },
                                bgColor: AppColors.kWhite,
                                style: FontSize.txt12_400,
                                hintText: 'Enter your email address',
                              ),
                              if (signupController.proceedToPassword)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Dimensions.PADDING_SIZE_10.spaceY,
                                    const Text('Password',
                                        style: FontSize.txt14_600),
                                    Dimensions.PADDING_SIZE_10.spaceY,
                                    CustomTextField(
                                      enabled: !signupController.isErrorOccured
                                          ? true
                                          : false,
                                      isObscure: true,
                                      controller:
                                          signupController.passwordController,
                                      borderColor: AppColors.kTransparent,
                                      keyboardType: TextInputType.emailAddress,
                                      hintStyle: FontSize.txt12_400
                                          .copyWith(color: AppColors.kGraphite),
                                      bgColor: AppColors.kWhite,
                                      style: FontSize.txt12_400,
                                      hintText:
                                          'At least 8 characters, 1 uppercase, 1 number',
                                    ),
                                    Dimensions.PADDING_SIZE_10.spaceY,
                                    const Text('Confirm Password',
                                        style: FontSize.txt14_600),
                                    Dimensions.PADDING_SIZE_10.spaceY,
                                    CustomTextField(
                                      enabled: !signupController.isErrorOccured
                                          ? true
                                          : false,
                                      isObscure: true,
                                      controller: signupController
                                          .confirmPasswordController,
                                      borderColor: AppColors.kTransparent,
                                      keyboardType: TextInputType.emailAddress,
                                      hintStyle: FontSize.txt12_400
                                          .copyWith(color: AppColors.kGraphite),
                                      bgColor: AppColors.kWhite,
                                      style: FontSize.txt12_400,
                                      hintText: 'Confirm Password',
                                    ),
                                  ],
                                ),
                              Dimensions.PADDING_SIZE_10.spaceY,
                              Dimensions.PADDING_SIZE_10.spaceY,
                              GetBuilder<NewSignupController>(
                                id: 'button',
                                builder: (controller) {
                                  return Container(
                                    margin: EdgeInsets.symmetric(
                                      horizontal:
                                          Get.mediaQuery.size.width * 0.055,
                                    ),
                                    child: CustomButtonGradient(
                                      isLoader: signupController.isLoading,
                                      onTap: () async {
                                        Get.focusScope?.unfocus();
                                        // Get.to(() => OtpVerificationScreen());
                                        // Get.dialog(OtpVerificationDialog(
                                        //   email: 'abc@gmail.com',
                                        // ));
                                        if (!signupController
                                            .isSignupPageLoaded) {
                                          Get.back();
                                          Get.dialog(DialogPopup(
                                            addSpacing: false,
                                            canCancel: false,
                                            showHeader: false,
                                            showProgressIndicator: true,
                                            text: 'Retrying...',
                                          ));
                                          await Future.delayed(
                                              Duration(seconds: 3));
                                          Get.back();
                                          Get.to(() => ImprovedSignupScreen());
                                          return;
                                        }
                                        if (!signupController
                                            .proceedToPassword) {
                                          bool isEmailValid = signupController
                                              .isEmailAddressValid(
                                                  signupController
                                                      .emailController.text
                                                      .trim());
                                          log('Is Email valid : $isEmailValid');
                                          Get.dialog(DialogPopup(
                                            text:
                                                'Confirm your email address\n\n"${signupController.emailController.text.trim()}"',
                                            onConfirm: signupController
                                                .sendVerificationCode,
                                          ));
                                        } else if (signupController
                                            .proceedToPassword) {
                                          if (signupController
                                                  .passwordController.text
                                                  .trim() !=
                                              signupController
                                                  .confirmPasswordController
                                                  .text
                                                  .trim()) {
                                            Get.snackbar('Error',
                                                'Passwords do not match, please try again',
                                                backgroundColor: AppColors.kRed,
                                                colorText: AppColors.kWhite);
                                            return;
                                          }
                                          bool isPasswordValid =
                                              signupController.validatePassword(
                                                  signupController
                                                      .passwordController.text
                                                      .trim());
                                          if (isPasswordValid) {
                                            signupController.createAccount();
                                          }
                                        }
                                      },
                                      text: !signupController.proceedToPassword
                                          ? controller.mainButtonText
                                          : 'Create Account',
                                    ),
                                  );
                                },
                              ),
                              Dimensions.PADDING_SIZE_15.spaceY,
                              Row(
                                children: [
                                  Expanded(
                                      child: Divider(
                                    thickness: 0.5,
                                    color: AppColors.kGrey.withOpacity(0.4),
                                  )),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: Text(
                                      style: FontSize.txt10_400,
                                      'OR',
                                    ),
                                  ),
                                  Expanded(
                                      child: Divider(
                                    thickness: 0.5,
                                    color: AppColors.kGrey.withOpacity(0.4),
                                  )),
                                ],
                              ),
                              Dimensions.PADDING_SIZE_15.spaceY,
                              CustomButton(
                                onTap: () {
                                  // authController.signInWithAzureB2C(context);
                                  Get.dialog(
                                    DialogPopup(
                                      addSpacing: false,
                                      onConfirm: () {
                                        Get.find<AuthController>()
                                            .signInWithAzureB2C(context,
                                                domainHint: 'google.com');
                                      },
                                      text:
                                          'Open browser to complete the sign in process?',
                                      canCancel: true,
                                    ),
                                  );
                                },
                                text: 'Continue with Google',
                                isSvg: true,
                                textColor: AppColors.kBlack,
                                bgColor: AppColors.kWhite,
                                borderColor: AppColors.kWhite,
                                hasIcon: true,
                                icon: ImagesSvg.google,
                              ),
                              // Dimensions.PADDING_SIZE_15.spaceY,
                              // CustomButton(
                              //   onTap: () {
                              //     // authController.signInWithAzureB2C(context);
                              //     Get.dialog(
                              //       DialogPopup(
                              //         addSpacing: false,
                              //         onConfirm: () {
                              //           Get.back();
                              //         },
                              //         text:
                              //             'Coming soon\nPlease try continue with Google meanwhile.',
                              //         canCancel: true,
                              //       ),
                              //     );
                              //   },
                              //   text: 'Continue with Facebook',
                              //   isSvg: true,
                              //   bgColor: AppColors.kWhite,
                              //   textColor: AppColors.kBlack,
                              //   borderColor: AppColors.kWhite,
                              //   hasIcon: true,
                              //   icon: ImagesSvg.facebook,
                              // ),
                              Dimensions.PADDING_SIZE_20.spaceY,
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Already have account? ",
                                          style: FontSize.txt12_500.copyWith(
                                              color: AppColors.kGraphite),
                                        ),
                                        TextSpan(
                                          text: "Sign In",
                                          style: FontSize.txt12_500.copyWith(
                                              color: AppColors.kRoyalBlue),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              FocusScope.of(context).unfocus();
                                              Get.back();

                                              // authController
                                              //     .signInWithAzureB2C(context);

                                              // Code to open Sign Up page
                                            },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                //WEBVIEW
                // Opacity(
                //   opacity: 0,
                //   child: SizedBox(
                //     height: 1,
                //     width: 1,
                //     child:
                //         WebViewWidget(controller: signupController.controller),
                //   ),
                // ),
              ],
            ),
          ),
        );
      },
    );
  }
}
