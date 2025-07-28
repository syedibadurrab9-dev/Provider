import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/controllers/dashboard_controller.dart';
import 'package:jothidam/controllers/setup_account_controller_2.dart';
import 'package:jothidam/utilities/AppConstants.dart';
import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
import 'package:jothidam/utilities/customWidgets/customButton.dart';
import 'package:jothidam/utilities/customWidgets/customSnackbar.dart';
import 'package:jothidam/utilities/fontsizes.dart';

import '../../utilities/colorconstant.dart';
import '../../utilities/customWidgets/customButtonGradient.dart';
import '../../utilities/debug.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'components/gradient_check.dart';

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AccountSetupProviderController2>(
        id: 'terms&condition',
        builder: (controller) {
          return Scaffold(
            body: Column(
              children: [
                CustomHeader(
                  title: AppLocalizations.of(context)!.termsAndConditions,
                ),
                const Expanded(
                  child: Scrollbar(
                    thumbVisibility: true,
                    thickness: 8.0,
                    radius: Radius.circular(10),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nam euismod, nunc nec cursus viverra, ex lectus gravida libero, in tristique justo magna sed libero. Quisque sit amet purus a libero viverra fermentum. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia curae; Integer scelerisque ipsum ac mauris pretium tincidunt. Fusce aliquet dictum sapien, ac venenatis mi faucibus at. Donec luctus consequat metus, id bibendum neque vehicula a. Integer feugiat posuere mauris, ut sollicitudin sem gravida et. Vivamus vitae magna eu purus fermentum vehicula. Vivamus sollicitudin, nisl in facilisis volutpat, nunc orci volutpat enim, id feugiat nunc ex a orci. Mauris in ullamcorper arcu, sit amet tristique purus. Ut fringilla, erat non accumsan varius, lectus magna sollicitudin erat, sed venenatis enim mauris id libero. Curabitur nec velit vitae magna pharetra posuere sed sed libero. Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. Integer eu nulla efficitur, fermentum purus sit amet, fermentum arcu. Sed cursus sit amet dolor ac fermentum. Vivamus eget nunc ipsum. Morbi vehicula turpis nec purus interdum bibendum. Quisque faucibus magna nec turpis dignissim efficitur. Vestibulum nec est vel lectus volutpat dapibus. Aliquam erat volutpat. Quisque maximus metus eu ante gravida dignissim. Aliquam eget orci lacus. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia curae; Ut sit amet bibendum nunc. Fusce nec dolor ac nisi euismod eleifend. Quisque a lacus velit. Proin congue, velit sit amet pulvinar sollicitudin, sem neque lobortis metus, vel tincidunt risus nisi sit amet turpis. Phasellus interdum, leo in feugiat tincidunt, felis risus aliquet orci, sed sagittis felis velit vel tortor. Mauris et purus turpis. Fusce dapibus nulla magna, a malesuada velit consequat a. Cras efficitur, est a sagittis consectetur, justo felis scelerisque erat, sed fermentum lorem metus sed augue. Ut vel pharetra purus. Donec ut egestas metus. Curabitur fermentum felis sit amet urna posuere, eu egestas urna sagittis. Vestibulum rhoncus risus nec neque facilisis luctus. Nam posuere dignissim tincidunt. Etiam tincidunt velit et justo pretium, sed posuere tortor tincidunt. Proin luctus diam nec dui vestibulum malesuada. Donec sagittis, magna sed laoreet laoreet, justo quam tincidunt sapien, sit amet dictum eros ligula non dolor. Sed fringilla odio non libero consectetur, nec varius ligula vehicula.',
                        style: FontSize.txt14_400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      gradientCheck(controller.isChecked, () {
                        controller.isChecked.value = !controller.isChecked.value;
                        controller.update(['terms&condition']);
                        // Optional: Do something when the checkbox is toggled
                      }, ''),
                      const SizedBox(width: 10),
                      Flexible(
                        child: RichText(
                          text: TextSpan(
                            style: FontSize.txt12_600
                                .copyWith(color: AppColors.kBlack), // Default text style
                            children: <TextSpan>[
                              TextSpan(text: AppLocalizations.of(context)!.byTappingAgree),
                              TextSpan(
                                text: AppLocalizations.of(context)!.termsAndConditions,
                                style: FontSize.txt12_600.copyWith(color: AppColors.kBlack),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    // Code to open Terms & Conditions
                                  },
                              ),
                              TextSpan(text: ' ${AppLocalizations.of(context)!.and} '),
                              TextSpan(
                                text: AppLocalizations.of(context)!.privacyPolicy,
                                style: FontSize.txt12_600.copyWith(color: AppColors.kBlack),

                                // style: FontSize.txt12_600.copyWith(color: AppColors.kRoyalBlue),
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
                    ],
                  ),
                  const SizedBox(height: 10),
                  controller.isChecked.value
                      ? CustomButtonGradient(
                          onTap: () async {
                            if (controller.isChecked.value) {
                              saveAccountSetup(context, controller);
                            } else {
                              showCustomSnackBar(
                                  context: context, text: "Please agree to terms & condition's");
                            }
                          },
                          text: AppLocalizations.of(context)!.verifyAndCreateAccount,
                          vertical: 15,
                          isLoader: controller.isLoading,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                  colors: AppColors.kDashboardGradient,
                                  stops: [0, 1],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight)),
                          textColor: AppColors.kWhite,
                        )
                      : CustomButton(
                          onTap: () {},
                          vertical: 14,
                          radiusValue: 24,
                          bgColor: AppColors.kMetallic,
                          borderColor: AppColors.kMetallic,
                          text: AppLocalizations.of(context)!.verifyAndCreateAccount,
                        ),
                ],
              ),
            ),
          );
        });
  }

  void saveAccountSetup(BuildContext context, AccountSetupProviderController2 cont) async {
    try {
      cont.userModel.termsAndCondition = true;
      cont.updateAndSubmitUserAccount(context).then((status) async {
        if (status.isSuccess) {
          DashboardController cont = Get.find();
          cont.initializeData();
          context.go(RouteConstant.dashboard);

          showCustomSnackBar(
              text: "Data added Successfully", context: context, backgroundColor: Colors.green);
        } else {
          showCustomSnackBar(text: status.message, context: context);
        }
      });
    } catch (e) {
      debug(e);
    }
  }
}
