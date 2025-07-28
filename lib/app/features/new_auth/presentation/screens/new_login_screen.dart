import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_login_controller.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/improved_forget_password_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/improved_signup_screen.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/customButton.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/gradient_text.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/privacy_policy_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/signup_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/forget_password_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/terms_and_conditions_screen.dart';
import 'package:jothidam/app/features/app_intro/presentation/screens/splash_screen.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class NewLoginScreen extends StatefulWidget {
  NewLoginScreen({super.key});

  @override
  State<NewLoginScreen> createState() => _NewLoginScreenState();
}

class _NewLoginScreenState extends State<NewLoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: GetBuilder(
          init: NewLoginController(),
          id: 'newLoginScreen',
          builder: (loginController) {
            return Stack(
              children: [
                Container(
                  height: AppSizes.screenHeight * 0.4,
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
                          Text('Welcome Back'.tr,
                              style: FontSize.txt18_600
                                  .copyWith(color: AppColors.kWhite)),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          Text('Please sign in to continue'.tr,
                              style: FontSize.txt12_500
                                  .copyWith(color: AppColors.kWhite)),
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
                      height: AppSizes.screenHeight * 0.7,
                      color: AppColors.kWhite,
                      child: SingleChildScrollView(
                        child: Padding(
                          padding:
                              const EdgeInsets.all(Dimensions.PADDING_SIZE_16),
                          child: Form(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Dimensions.PADDING_SIZE_15.spaceY,
                                Text('Email', style: FontSize.txt14_600),
                                Dimensions.PADDING_SIZE_10.spaceY,
                                CustomTextField(
                                  enabled: true,
                                  controller: loginController.emailController,
                                  borderColor: AppColors.kTransparent,
                                  keyboardType: TextInputType.emailAddress,
                                  hintStyle: FontSize.txt12_400
                                      .copyWith(color: AppColors.kGraphite),
                                  bgColor: AppColors.kWhite,
                                  style: FontSize.txt12_400,
                                  hintText: 'Enter your email here',
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter your email';
                                    }
                                    return null;
                                  },
                                ),
                                Dimensions.PADDING_SIZE_15.spaceY,
                                Text('Password'.tr, style: FontSize.txt14_600),
                                Dimensions.PADDING_SIZE_10.spaceY,
                                CustomTextField(
                                  enabled: true,
                                  controller:
                                      loginController.passwordController,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Please enter your password';
                                    }
                                    return null;
                                  },
                                  borderColor: AppColors.kTransparent,
                                  keyboardType: TextInputType.visiblePassword,
                                  hintStyle: FontSize.txt12_400
                                      .copyWith(color: AppColors.kGraphite),
                                  isObscure: true,
                                  bgColor: AppColors.kWhite,
                                  style: FontSize.txt12_400,
                                  hintText: 'Enter your password here',
                                ),
                                Dimensions.PADDING_SIZE_15.spaceY,
                                InkWell(
                                  onTap: () {
                                    Get.to(
                                        () => ImprovedForgetPasswordScreen());
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      GradientText(
                                        "${'Forget password'.tr}?",
                                        style: FontSize.txt14_600,
                                        gradient: const LinearGradient(
                                          colors: AppColors.kAppGradient,
                                          stops: [0, 1],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      // if (loginController.isLoading)
                                      //   LoadingAnimationWidget
                                      //       .horizontalRotatingDots(
                                      //           color: AppColors.kBlue,
                                      //           size: 40),
                                      // if (!loginController.isLoading)
                                      //   SizedBox(
                                      //     width: 5,
                                      //   ),
                                      if (!loginController.isLoading)
                                        Text(
                                            loginController.isErrorOccured
                                                ? loginController
                                                    .errorDescription
                                                : '',
                                            style: FontSize.txt12_500.copyWith(
                                                color: !loginController
                                                            .isLoading &&
                                                        !loginController
                                                            .isErrorOccured
                                                    ? Colors.green
                                                    : loginController
                                                            .isErrorOccured
                                                        ? Colors.red
                                                        : AppColors.kGraphite)),
                                      if (!loginController.isLoading)
                                        SizedBox(
                                          width: 5,
                                        ),
                                      // if (!loginController.isLoading &&
                                      //     !loginController.isErrorOccured)
                                      //   Image.asset(
                                      //     'assets/icons/azure.png',
                                      //     fit: BoxFit.fitHeight,
                                      //   ),
                                      if (loginController.isLoading)
                                        CircularProgressIndicator(
                                          strokeAlign: -4,
                                          strokeCap: StrokeCap.round,
                                        )
                                    ],
                                  ),
                                ),
                                Dimensions.PADDING_SIZE_15.spaceY,
                                // Dimensions.PADDING_SIZE_20.spaceY,
                                if (!loginController.isLoading &&
                                    !loginController.isErrorOccured)
                                  GetBuilder<AuthController>(
                                      id: 'SignInButton',
                                      builder: (controller) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal:
                                                  Dimensions.PADDING_SIZE_16),
                                          child: CustomButtonGradient(
                                            isLoader:
                                                controller.isLoading.value,
                                            onTap: () {
                                              if (loginController
                                                  .isErrorOccured) {
                                                Get.snackbar('Error',
                                                    'There is a problem communicating with our servers. Please try again.',
                                                    snackPosition:
                                                        SnackPosition.TOP,
                                                    backgroundColor: Colors.red,
                                                    colorText: Colors.white,
                                                    duration: const Duration(
                                                        seconds: 10),
                                                    mainButton: TextButton(
                                                        onPressed: () async {
                                                          await Get
                                                              .closeCurrentSnackbar();
                                                          Get.offAll(() =>
                                                              SplashScreen());
                                                        },
                                                        child: Text(
                                                          'Retry',
                                                          style: FontSize
                                                              .txt14_600
                                                              .copyWith(
                                                                  color: Colors
                                                                      .white),
                                                        )));
                                                return;
                                              }
                                              // controller.signInWithAzureB2C(context);
                                              // Get.to(()=> TempLogin());

                                              if (true) {
                                                controller
                                                    .updateSigninButton(true);
                                                log('Filling form');

                                                loginController
                                                    .fillFormAndSubmit();
                                                FocusScope.of(context)
                                                    .unfocus();
                                              }
                                            },
                                            vertical: 16,
                                            text: loginController.mainBtnText,
                                          ),
                                        );
                                      }),
                                Dimensions.PADDING_SIZE_15.spaceY,
                                Row(
                                  children: [
                                    const Spacer(),
                                    Expanded(
                                      flex: 6,
                                      child: RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          style: FontSize.txt10_400.copyWith(
                                              color: AppColors.kBlack),
                                          children: <TextSpan>[
                                            TextSpan(
                                                text:
                                                    'By tapping sign in, you\'re agreeing to'),
                                            TextSpan(
                                              text: 'Terms & Conditions'.tr,
                                              style: FontSize.txt10_400
                                                  .copyWith(
                                                      color:
                                                          AppColors.kRoyalBlue),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () {
                                                  Get.to(() =>
                                                      const TermsAndConditionsScreen());
                                                },
                                            ),
                                            TextSpan(text: ' ${'and'.tr} '),
                                            TextSpan(
                                              text: 'Privacy Policy'.tr,
                                              style: FontSize.txt10_400
                                                  .copyWith(
                                                      color:
                                                          AppColors.kRoyalBlue),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () {
                                                  Get.to(() =>
                                                      const PrivacyPolicyScreen());
                                                },
                                            ),
                                            const TextSpan(text: '.'),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Spacer()
                                  ],
                                ),
                                Dimensions.PADDING_SIZE_15.spaceY,
                                Row(
                                  children: [
                                    Expanded(
                                        child: Divider(
                                      thickness: 0.5,
                                      color: AppColors.kGrey.withOpacity(0.2),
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
                                      color: AppColors.kGrey.withOpacity(0.2),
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
                                          loginController.authController
                                              .signInWithAzureB2C(context,
                                                  domainHint: 'google.com');
                                        },
                                        text:
                                            'Open bowser to complete the sign in process?',
                                        canCancel: true,
                                      ),
                                    );
                                  },
                                  text: 'Continue with Google'.tr,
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
                                //   text: 'Continue with Facebook'.tr,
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
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(() => ImprovedSignupScreen());
                                      },
                                      child: RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  "${'Don\'t have an account'.tr}?",
                                              style: FontSize.txt12_500
                                                  .copyWith(
                                                      color:
                                                          AppColors.kGraphite),
                                            ),
                                            TextSpan(
                                              text: " ${'Sign up'.tr}",
                                              style: FontSize.txt12_500
                                                  .copyWith(
                                                      color:
                                                          AppColors.kRoyalBlue),
                                            ),
                                          ],
                                        ),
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
                ),
                //WEBVIEW
                // Opacity(
                //   opacity: 0,
                //   child: SizedBox(
                //     height: 1,
                //     width: 1,
                //     child: WebViewWidget(controller: controller),
                //   ),
                // ),
              ],
            );
          },
        ),
      ),
    );
  }
}
