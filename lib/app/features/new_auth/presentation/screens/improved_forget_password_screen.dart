import 'dart:developer';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/customButton.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_forget_password_controller.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_login_controller.dart';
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

class ImprovedForgetPasswordScreen extends StatelessWidget {
  const ImprovedForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Get.find<NewLoginController>().clearWebViewData()
            ..then((value) {
              Get.find<NewLoginController>().controller.clearCache();

              Get.find<NewLoginController>().initializeWebView();
            });
        }
      },
      child: GetBuilder(
        id: 'forgetPasswordScreen',
        init: NewForgetPasswordController(),
        builder: (forgetPasswordController) {
          return Scaffold(
            body: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Stack(
                children: [
                  Container(
                    height: AppSizes.screenHeight * 0.6,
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
                            const Spacer(flex: 1),
                            Image.asset(
                              ImagesPng.loginLogo,
                              scale: 2,
                            ),
                            Dimensions.PADDING_SIZE_24.spaceY,
                            Text('Forgot Password?',
                                style: FontSize.txt18_600
                                    .copyWith(color: AppColors.kWhite)),
                            Dimensions.PADDING_SIZE_10.spaceY,
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Verify your email to reset password',
                                    style: FontSize.txt12_500
                                        .copyWith(color: AppColors.kWhite)),
                                // if (forgetPasswordController.isLoading)
                                //   CircularProgressIndicator(
                                //     color: Colors.white,
                                //     strokeCap: StrokeCap.round,
                                //     strokeAlign: -12,
                                //     strokeWidth: 2,
                                //   ),
                                // if (!forgetPasswordController.isLoading)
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
                        height: AppSizes.screenHeight * 0.65,
                        color: AppColors.kWhite,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(
                                Dimensions.PADDING_SIZE_16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Dimensions.PADDING_SIZE_15.spaceY,
                                Row(
                                  children: [
                                    const Text('Email',
                                        style: FontSize.txt14_600),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                        forgetPasswordController.emailVerified
                                            ? '( Verified )'
                                            : 'Not verified',
                                        style: FontSize.txt10_500.copyWith(
                                            color: forgetPasswordController
                                                    .emailVerified
                                                ? AppColors.kGreen
                                                : AppColors.kRed)),
                                  ],
                                ),
                                Dimensions.PADDING_SIZE_10.spaceY,
                                CustomTextField(
                                  enabled: true,
                                  controller:
                                      forgetPasswordController.emailController,
                                  borderColor: AppColors.kTransparent,
                                  keyboardType: TextInputType.emailAddress,
                                  hintStyle: FontSize.txt12_400
                                      .copyWith(color: AppColors.kGraphite),
                                  onChanged: (value) {
                                    forgetPasswordController
                                        .emailController.text = value;
                                  },
                                  bgColor: AppColors.kWhite,
                                  style: FontSize.txt12_400,
                                  hintText: 'Enter your email address',
                                ),
                                if (!forgetPasswordController.emailVerified &&
                                    !forgetPasswordController.isErrorOccured)
                                  Column(
                                    children: [
                                      Dimensions.PADDING_SIZE_10.spaceY,
                                      Container(
                                        margin: EdgeInsets.symmetric(
                                          horizontal:
                                              Get.mediaQuery.size.width * 0.25,
                                        ),
                                        child: CustomButtonGradient(
                                            isLoader: forgetPasswordController
                                                .sendingCode,
                                            onTap: () {
                                              bool isEmailValid =
                                                  forgetPasswordController
                                                      .isEmailAddressValid(
                                                          forgetPasswordController
                                                              .emailController
                                                              .text
                                                              .trim());
                                              if (!isEmailValid) {
                                                return;
                                              }
                                              Get.dialog(DialogPopup(
                                                  text:
                                                      'Confirm your email address\n\n${forgetPasswordController.emailController.text.trim()}',
                                                  onConfirm: () {
                                                    forgetPasswordController
                                                        .sendVerificationCode();
                                                  }));
                                            },
                                            text: 'Verify'),
                                      ),
                                    ],
                                  ),
                                //Password Sections
                                if (forgetPasswordController.showPasswordFields)
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Dimensions.PADDING_SIZE_10.spaceY,
                                          const Text('Password',
                                              style: FontSize.txt14_600),
                                          Dimensions.PADDING_SIZE_10.spaceY,
                                          CustomTextField(
                                            enabled: !forgetPasswordController
                                                        .isErrorOccured &&
                                                    forgetPasswordController
                                                        .emailVerified
                                                ? true
                                                : false,
                                            isObscure: true,
                                            controller: forgetPasswordController
                                                .passwordController,
                                            borderColor: AppColors.kTransparent,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            hintStyle: FontSize.txt12_400
                                                .copyWith(
                                                    color: AppColors.kGraphite),
                                            bgColor: AppColors.kWhite,
                                            style: FontSize.txt12_400,
                                            hintText: 'At least 8 characters',
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Dimensions.PADDING_SIZE_10.spaceY,
                                          const Text('Confirm Password',
                                              style: FontSize.txt14_600),
                                          Dimensions.PADDING_SIZE_10.spaceY,
                                          CustomTextField(
                                            enabled: !forgetPasswordController
                                                        .isErrorOccured &&
                                                    forgetPasswordController
                                                        .emailVerified
                                                ? true
                                                : false,
                                            isObscure: true,
                                            controller: forgetPasswordController
                                                .confirmPasswordController,
                                            borderColor: AppColors.kTransparent,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            hintStyle: FontSize.txt12_400
                                                .copyWith(
                                                    color: AppColors.kGraphite),
                                            bgColor: AppColors.kWhite,
                                            style: FontSize.txt12_400,
                                            hintText: 'At least 8 characters',
                                          ),
                                        ],
                                      ),
                                      Dimensions.PADDING_SIZE_10.spaceY,
                                      Dimensions.PADDING_SIZE_10.spaceY,
                                      GetBuilder<NewForgetPasswordController>(
                                        id: 'button',
                                        builder: (controller) {
                                          return Container(
                                            margin: EdgeInsets.symmetric(
                                              horizontal:
                                                  Get.mediaQuery.size.width *
                                                      0.055,
                                            ),
                                            child: CustomButtonGradient(
                                                isLoader:
                                                    forgetPasswordController
                                                        .isLoading,
                                                onTap: () async {
                                                  Get.focusScope?.unfocus();
                                                  // Get.to(() => OtpVerificationScreen());
                                                  // Get.dialog(OtpVerificationDialog(
                                                  //   email: 'abc@gmail.com',
                                                  // ));
                                                  // if (!forgetPasswordController
                                                  //     .isSignupPageLoaded) {
                                                  //   Get.back();
                                                  //   Get.dialog(DialogPopup(
                                                  //     addSpacing: false,
                                                  //     canCancel: false,
                                                  //     showHeader: false,
                                                  //     showProgressIndicator: true,
                                                  //     text: 'Retrying...',
                                                  //   ));
                                                  //   await Future.delayed(
                                                  //       Duration(seconds: 3));
                                                  //   Get.back();
                                                  //   Get.to(
                                                  //       () => ImprovedForgetPasswordScreen());
                                                  //   return;
                                                  // }
                                                  // if (!forgetPasswordController
                                                  //     .proceedToPassword) {
                                                  //   bool isEmailValid = forgetPasswordController
                                                  //       .isEmailAddressValid(
                                                  //           forgetPasswordController
                                                  //               .emailController.text
                                                  //               .trim());
                                                  //   log('Is Email valid : $isEmailValid');
                                                  //   Get.dialog(DialogPopup(
                                                  //     text:
                                                  //         'Confirm your email address\n\n"${forgetPasswordController.emailController.text.trim()}"',
                                                  //     onConfirm: forgetPasswordController
                                                  //         .sendVerificationCode,
                                                  //   ));
                                                  // } else if (forgetPasswordController
                                                  //     .proceedToPassword) {
                                                  //   bool isPasswordValid =
                                                  //       forgetPasswordController
                                                  //           .validatePassword(
                                                  //               forgetPasswordController
                                                  //                   .passwordController
                                                  //                   .text
                                                  //                   .trim());
                                                  //   if (isPasswordValid) {
                                                  //     forgetPasswordController.createAccount();
                                                  //   }
                                                  // }
                                                  forgetPasswordController
                                                      .validatePasswordAndChange();
                                                },
                                                text:
                                                    controller.mainButtonText),
                                          );
                                        },
                                      ),
                                      Dimensions.PADDING_SIZE_15.spaceY,
                                    ],
                                  ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "Go back to ",
                                            style: FontSize.txt12_500.copyWith(
                                                color: AppColors.kGraphite),
                                          ),
                                          TextSpan(
                                            text: "Sign In",
                                            style: FontSize.txt12_500.copyWith(
                                                color: AppColors.kRoyalBlue),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                FocusScope.of(context)
                                                    .unfocus();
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
                  //         WebViewWidget(controller: forgetPasswordController.controller),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
