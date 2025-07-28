import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:jothidam/controllers/auth_controller.dart';
import 'package:jothidam/utilities/app_size.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/customWidgets/customButton.dart';
import 'package:jothidam/utilities/customWidgets/customButtonGradient.dart';
import 'package:jothidam/utilities/customWidgets/customTextfield.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:jothidam/utilities/images.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../utilities/customWidgets/gradient_text.dart';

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
                image: DecorationImage(image: AssetImage(ImagesPng.loginHead), fit: BoxFit.cover),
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
                      Text('${AppLocalizations.of(context)!.welcome}!',
                          style: FontSize.txt18_600.copyWith(color: AppColors.kWhite)),
                      Dimensions.PADDING_SIZE_10.spaceY,
                      Text(AppLocalizations.of(context)!.pleaseSignInToContinueWithTheApp,
                          style: FontSize.txt12_500.copyWith(color: AppColors.kWhite)),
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
                    topLeft: Radius.circular(24), topRight: Radius.circular(40)),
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
                          Text(
                            AppLocalizations.of(context)!.phoneNo,
                            style: FontSize.txt14_600,
                          ),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          Container(
                            color: AppColors.kWhite,
                            child: InternationalPhoneNumberInput(
                              onInputChanged: (PhoneNumber number) {},
                              onInputValidated: (bool value) {
                                print(value);
                              },
                              selectorConfig: const SelectorConfig(
                                selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                                showFlags: true,
                                leadingPadding: 12,
                                useEmoji: true,
                              ),
                              ignoreBlank: false,
                              // focusNode: controller.phoneFocus,
                              textStyle: FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                              initialValue: PhoneNumber(isoCode: 'IN'),
                              autoValidateMode: AutovalidateMode.disabled,
                              selectorTextStyle:
                                  FontSize.txt14_400.copyWith(color: AppColors.kGraphite),
                              textFieldController: TextEditingController(),
                              formatInput: true,
                              keyboardType: const TextInputType.numberWithOptions(
                                  signed: true, decimal: true),
                              inputDecoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                                hintText: AppLocalizations.of(context)!.enterMobileNumber,
                              ),
                              spaceBetweenSelectorAndTextField: 0,
                              onFieldSubmitted: (String value) {
                                print(value);
                              },
                            ),
                          ),
                          Dimensions.PADDING_SIZE_15.spaceY,
                          Text(
                            AppLocalizations.of(context)!.password,
                            style: FontSize.txt14_600,
                          ),
                          Dimensions.PADDING_SIZE_10.spaceY,
                          CustomTextField(
                            borderColor: AppColors.kTransparent,
                            keyboardType: TextInputType.visiblePassword,
                            hintStyle: FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
                            isObscure: true,
                            bgColor: AppColors.kWhite,
                            style: FontSize.txt12_400,
                            hintText: AppLocalizations.of(context)?.atLeastCharacter,
                          ),
                          Dimensions.PADDING_SIZE_15.spaceY,
                          InkWell(
                            onTap: () {},
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GradientText(
                                  "${AppLocalizations.of(context)!.forgotPassword}?",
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
                                    text: AppLocalizations.of(context)!.signIn,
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
                                        .copyWith(color: AppColors.kBlack), // Default text style
                                    children: <TextSpan>[
                                      TextSpan(text: AppLocalizations.of(context)!.byTappingAgree),
                                      TextSpan(
                                        text: AppLocalizations.of(context)!.termsAndConditions,
                                        style: FontSize.txt10_400
                                            .copyWith(color: AppColors.kRoyalBlue),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            // Code to open Terms & Conditions
                                          },
                                      ),
                                      TextSpan(text: ' ${AppLocalizations.of(context)!.and} '),
                                      TextSpan(
                                        text: AppLocalizations.of(context)!.privacyPolicy,
                                        style: FontSize.txt10_400
                                            .copyWith(color: AppColors.kRoyalBlue),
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
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  style: FontSize.txt10_400,
                                  AppLocalizations.of(context)!.oR,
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
                            text: AppLocalizations.of(context)!.continueWithGoogle,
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
                            text: AppLocalizations.of(context)!.continueWithFacebook,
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
                                      text: "${AppLocalizations.of(context)!.doNotHaveAccount}?",
                                      style:
                                          FontSize.txt12_500.copyWith(color: AppColors.kGraphite),
                                    ),
                                    TextSpan(
                                      text: " ${AppLocalizations.of(context)!.signUp}",
                                      style:
                                          FontSize.txt12_500.copyWith(color: AppColors.kRoyalBlue),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          FocusScope.of(context).unfocus();
                                          authController.signInWithAzureB2C(context);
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
