import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/app/config/cache/auth/presentation/controllers/auth_controller.dart';
import 'package:jothidam/app/config/app_size.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/customButton.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';

import '../widgets/gradient_text.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Stack(
          children: [
            Container(
              height: AppSizes.screenHeight * 0.4,
              decoration: const BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(ImagesPng.loginHead), fit: BoxFit.cover),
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
                      const Spacer(
                        flex: 2,
                      ),
                      Image.asset(
                        ImagesPng.loginLogo,
                        scale: 2,
                      ),
                      Dimensions.PADDING_SIZE_24.spaceY,
                      Text('Welcome!',
                          style: FontSize.txt18_600
                              .copyWith(color: AppColors.kWhite)),
                      Dimensions.PADDING_SIZE_10.spaceY,
                      Text('Please sign in to continue with the app',
                          style: FontSize.txt12_500
                              .copyWith(color: AppColors.kWhite)),
                      const Spacer(
                        flex: 8,
                      ),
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
                      padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Dimensions.PADDING_SIZE_16.spaceY,
                          const Text(
                            'Phone Number',
                            style: FontSize.txt14_600,
                          ),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          Container(
                            color: AppColors.kWhite,
                            child: InternationalPhoneNumberInput(
                              onInputChanged: (PhoneNumber number) {},
                              onInputValidated: (bool value) {},
                              selectorConfig: const SelectorConfig(
                                selectorType:
                                    PhoneInputSelectorType.BOTTOM_SHEET,
                                showFlags: true,
                                leadingPadding: 12,
                                useEmoji: true,
                              ),
                              ignoreBlank: false,
                              // focusNode: controller.phoneFocus,
                              textStyle: FontSize.txt14_400
                                  .copyWith(color: AppColors.kGraphite),
                              initialValue: PhoneNumber(isoCode: 'IN'),
                              autoValidateMode: AutovalidateMode.disabled,
                              selectorTextStyle: FontSize.txt14_400
                                  .copyWith(color: AppColors.kGraphite),
                              textFieldController: TextEditingController(),
                              formatInput: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      signed: true, decimal: true),
                              inputDecoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                hintText: 'Enter your phone number',
                              ),
                              spaceBetweenSelectorAndTextField: 0,
                              onFieldSubmitted: (String value) {},
                            ),
                          ),
                          Dimensions.PADDING_SIZE_15.spaceY,
                          const Text(
                            'Password',
                            style: FontSize.txt14_600,
                          ),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          CustomTextField(
                            borderColor: AppColors.kTransparent,
                            keyboardType: TextInputType.visiblePassword,
                            hintStyle: FontSize.txt12_400
                                .copyWith(color: AppColors.kGraphite),
                            isObscure: true,
                            bgColor: AppColors.kWhite,
                            style: FontSize.txt12_400,
                            hintText: 'Enter your password',
                          ),
                          Dimensions.PADDING_SIZE_15.spaceY,
                          InkWell(
                            onTap: () {},
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GradientText(
                                  "Forgot Password?",
                                  style: FontSize.txt14_600,
                                  gradient: LinearGradient(
                                    colors: AppColors.kAppGradient,
                                    stops: [0, 1],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Dimensions.PADDING_SIZE_20.spaceY,
                          GetBuilder<AuthController>(
                              id: 'SignInButton',
                              builder: (controller) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.PADDING_SIZE_16),
                                  child: CustomButtonGradient(
                                    isLoader: controller.isLoading.value,
                                    onTap: () {
                                      FocusScope.of(context).unfocus();
                                      controller.signInWithAzureB2C(context);
                                    },
                                    vertical: 16,
                                    text: 'Sign in',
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
                                    style: FontSize.txt10_400
                                        .copyWith(color: AppColors.kBlack),
                                    // Default text style
                                    children: <TextSpan>[
                                      const TextSpan(
                                          text:
                                              'By tapping "Sign in", you agree to our '),
                                      TextSpan(
                                        text: 'Terms & Conditions',
                                        style: FontSize.txt10_400.copyWith(
                                            color: AppColors.kRoyalBlue),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            // Code to open Terms & Conditions
                                          },
                                      ),
                                      const TextSpan(text: ' and '),
                                      TextSpan(
                                        text: 'Privacy Policy',
                                        style: FontSize.txt10_400.copyWith(
                                            color: AppColors.kRoyalBlue),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            // Code to open Privacy Policy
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
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  style: FontSize.txt10_400,
                                  'or',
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
                              authController.signInWithAzureB2C(context);
                            },
                            text: 'Continue with Google',
                            isSvg: true,
                            textColor: AppColors.kBlack,
                            bgColor: AppColors.kWhite,
                            borderColor: AppColors.kWhite,
                            hasIcon: true,
                            icon: ImagesSvg.google,
                          ),
                          Dimensions.PADDING_SIZE_15.spaceY,
                          CustomButton(
                            onTap: () {
                              authController.signInWithAzureB2C(context);
                            },
                            text: 'Continue with Facebook',
                            isSvg: true,
                            bgColor: AppColors.kWhite,
                            textColor: AppColors.kBlack,
                            borderColor: AppColors.kWhite,
                            hasIcon: true,
                            icon: ImagesSvg.facebook,
                          ),
                          Dimensions.PADDING_SIZE_20.spaceY,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Do not have an account?",
                                      style: FontSize.txt12_500
                                          .copyWith(color: AppColors.kGraphite),
                                    ),
                                    TextSpan(
                                      text: " Sign up",
                                      style: FontSize.txt12_500.copyWith(
                                          color: AppColors.kRoyalBlue),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          FocusScope.of(context).unfocus();
                                          authController
                                              .signInWithAzureB2C(context);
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
          ],
        ),
      ),
    );
  }
}
