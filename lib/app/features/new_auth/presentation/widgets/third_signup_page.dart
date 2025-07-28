import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/cache/account_setup_1/presentation/widgets/customTextfield.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_auth_controller.dart';

class ThirdSignupPage extends StatelessWidget {
  final NewAuthController newAuthController;
  const ThirdSignupPage({super.key, required this.newAuthController});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Obx(
        () => Container(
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
                    'Lets secure your account with a password',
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
                    maxLines: 7,
                    textAlign: TextAlign.start,
                    'ℹ️ A strong password helps keep your account safe from attacks.\nYour password should contain:\n1. Atleast 8 characters\n2. Atleast 1 uppercase letter\n3. Atleast 1 lowercase letter\n4. Atleast 1 number',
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
                  controller: newAuthController.passwordController,
                  borderColor: AppColors.kTransparent,
                  keyboardType: TextInputType.visiblePassword,
                  isObscure: true,
                  hintStyle:
                      FontSize.txt12_400.copyWith(color: AppColors.kGraphite),
                  bgColor: AppColors.kWhite,
                  style: FontSize.txt12_400,
                  hintText: 'Create a password',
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
                          color: newAuthController.fieldValidationMessage.value
                                  .contains('✅')
                              ? Colors.green
                              : Colors.red,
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
                      onPressed: () {
                        bool isPasswordValid =
                            newAuthController.validatePassword(newAuthController
                                .passwordController.text
                                .trim());
                        if (isPasswordValid) {
                          newAuthController.createAccount();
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
