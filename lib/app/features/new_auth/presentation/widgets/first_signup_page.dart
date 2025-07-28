import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_auth_controller.dart';

class FirstSignupPage extends StatelessWidget {
  final NewAuthController newAuthController;
  const FirstSignupPage({super.key, required this.newAuthController});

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
                    'Lets first verify you',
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
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    'ℹ️ A working email address is all what we need.',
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
                CustomTextField(
                  enabled: true,
                  controller: newAuthController.emailController,
                  borderColor: AppColors.kTransparent,
                  keyboardType: TextInputType.emailAddress,
                  hintStyle:
                      FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
                  bgColor: AppColors.kWhite,
                  style: FontSize.txt12_400,
                  hintText: 'Enter your email address',
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: SizedBox(
                    height:
                        newAuthController.fieldValidationMessage.value.isEmpty
                            ? 0
                            : 20,
                    width:
                        newAuthController.fieldValidationMessage.value.isEmpty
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
                SizedBox(
                  height: 20,
                ),
                if (!newAuthController.isLoading.value)
                  IconButton(
                      style: ButtonStyle(
                          backgroundColor:
                              WidgetStatePropertyAll(AppColors.kWhite)),
                      onPressed: () async {
                        bool isEmailValid =
                            newAuthController.isEmailAddressValid(
                                newAuthController.emailController.text.trim());
                        if (isEmailValid) {
                          FocusScope.of(context).unfocus();

                          Get.dialog(DialogPopup(
                            text:
                                'Confirm your email address\n\n"${newAuthController.emailController.text.trim()}"',
                            onConfirm: newAuthController.sendVerificationCode,
                          ));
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
