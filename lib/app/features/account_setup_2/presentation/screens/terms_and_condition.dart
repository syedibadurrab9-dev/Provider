import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/core/widgets/snack.dart';

import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/features/account_setup_2/presentation/controllers/setup_account_controller_2.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/customButton.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/privacy_policy_screen.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/screens/terms_and_conditions_screen.dart';

import '../../../../config/colorconstant.dart';
import '../../../../core/widgets/customButtonGradient.dart';
import '../../../../config/cache/account_setup_1/presentation/widgets/gradient_check.dart';

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AccountSetupProviderController2>(
        id: 'terms&condition',
        builder: (controller) {
          return Scaffold(
            body: const Column(
              children: [
                CustomHeader(
                  title: 'Terms & Conditions',
                ),
                Expanded(
                  child: Scrollbar(
                    thumbVisibility: true,
                    thickness: 8.0,
                    radius: Radius.circular(10),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        '''Terms and Conditions for Jothidam
Last Updated: January 30, 2025
1. Introduction
Welcome to Jothidam ("we," "our," or "us"). By downloading, accessing, or using the Jothidam mobile application (the "App"), you agree to be bound by these Terms and Conditions. If you disagree with any part of these terms, you do not have permission to access the App.
2. Definitions

"Service" refers to the Jothidam mobile application
"User," "You," and "Your" refers to the person using our Service
"Content" refers to any information, data, text, files, or material uploaded or shared through the Service

3. Account Registration
3.1. You must be at least 18 years old to use the Service.
3.2. You may create an account using email, Facebook, or Google Sign-in.
3.3. Required information includes:

Full name
Email address
Phone number
Country of residence
Preferred language
Professional experience
Qualifications
3.4. You are responsible for maintaining the confidentiality of your account credentials.
3.5. You agree to provide accurate and complete information during registration.

4. Services Offered
4.1. Video and Audio Calling

Real-time communication services
File sharing during calls
Appointment scheduling

4.2. Payment Services

In-app wallet functionality
Payment processing through Stripe
Appointment booking fees

5. User Data and Privacy
5.1. We collect and process:

Personal information
Usage data
Device information
5.2. Data processing complies with applicable laws in India, Canada, Sri Lanka, and Singapore.
5.3. For complete information about data handling, please refer to our Privacy Policy.

6. Third-Party Services
We integrate with:

Azure B2C for identity management
Stripe for payment processing
Google and Facebook for authentication
Firebase for app functionality
Analytics services for app improvement

7. User Content
7.1. You retain rights to content you upload during calls.
7.2. You grant Jothidam a license to store and transmit content necessary for service operation.
7.3. Prohibited content includes:

Illegal material
Harmful or malicious content
Infringing content
Spam or unauthorized commercial content

8. Payment Terms
8.1. All payments are processed through Stripe.
8.2. Fees are non-refundable unless required by law.
8.3. You agree to provide accurate billing information.
8.4. All charges are in the displayed currency.
9. User Conduct
You agree not to:

Violate any laws
Impersonate others
Share inappropriate content
Interfere with service operation
Attempt unauthorized access

10. Intellectual Property
10.1. The App and its content are owned by Jothidam.
10.2. You may not copy, modify, or distribute our content without permission.
11. Termination
11.1. We may terminate or suspend your account for violations.
11.2. You may terminate your account at any time.
12. Limitation of Liability
12.1. Services are provided "as is."
12.2. We are not liable for indirect damages.
12.3. Our liability is limited to the amount paid for services.
13. Governing Law
These terms are governed by the laws of India, with consideration for international users' rights in Canada, Sri Lanka, and Singapore.
14. Changes to Terms
14.1. We may modify these terms at any time.
14.2. Continued use after changes constitutes acceptance.
15. Contact Information
For questions about these terms, contact Jothidam at jothidam@abc.com''',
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
                        controller.isChecked.value =
                            !controller.isChecked.value;
                        controller.update(['terms&condition']);
                      }, ''),
                      const SizedBox(width: 10),
                      Flexible(
                        child: RichText(
                          text: TextSpan(
                            style: FontSize.txt12_600
                                .copyWith(color: AppColors.kBlack),
                            // Default text style
                            children: <TextSpan>[
                              const TextSpan(
                                  text: 'By tapping agree, you agree to our '),
                              TextSpan(
                                text: 'Terms & Conditions',
                                style: FontSize.txt12_600
                                    .copyWith(color: AppColors.kBlack),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {},
                              ),
                              const TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: FontSize.txt12_600
                                    .copyWith(color: AppColors.kRoyalBlue),

                                // style: FontSize.txt12_600.copyWith(color: AppColors.kRoyalBlue),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Get.to(() => const PrivacyPolicyScreen());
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
                              Get.closeCurrentSnackbar().then((value) {
                                Snack.show(
                                  title: 'Error',
                                  message:
                                      'Please read and accept terms & condition',
                                  persistant: false,
                                  bgColor: Colors.red,
                                  snackPosition: SnackPosition.TOP,
                                  duration: const Duration(seconds: 15),
                                );
                              });
                            }
                          },
                          text: 'Verify and create account',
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
                          text: 'Verify & Create Account',
                        ),
                ],
              ),
            ),
          );
        });
  }

  void saveAccountSetup(
      BuildContext context, AccountSetupProviderController2 cont) async {
    try {
      cont.userModel.termsAndCondition = true;
      cont.updateAndSubmitUserAccount(context).then((status) async {
        if (status.isSuccess) {
          DashboardController cont = Get.find();
          cont.initializeData();
          Get.bottomSheet(
              isDismissible: false,
              enableDrag: false,
              backgroundColor: AppColors.kWhite,
              PopScope(
                canPop: false,
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Spacer(),
                      Image.asset(
                        'assets/account_setup/verification_success_tick.png',
                        height: 80,
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        'All Set!',
                        style: FontSize.txt16_600,
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Text(
                        'Your profile is active now',
                        style:
                            FontSize.txt13_400.copyWith(color: AppColors.kGrey),
                      ),
                      Spacer(),
                      Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: Dimensions.PADDING_SIZE_16),
                        child: CustomButtonGradient(
                            onTap: () async {
                              Get.back();
                              await Future.delayed(Duration(milliseconds: 500));
                              Get.offAll(
                                  transition: Transition.downToUp,
                                  duration: const Duration(milliseconds: 600),
                                  () => const DashboardScreen());
                            },
                            text: 'Continue'),
                      ),
                      SizedBox(
                        height: 13,
                      )
                    ],
                  ),
                ),
              ));
        } else {
          Get.closeCurrentSnackbar().then((value) {
            Snack.show(
              title: 'Error',
              message: 'Technical info : ${status.message}',
              persistant: false,
              bgColor: Colors.red,
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 15),
            );
          });
        }
      });
    } catch (e) {
      // Get.closeCurrentSnackbar().then((value) {
      //   Snack.show(
      //     title: 'Error',
      //     message: 'Technical info : ${e.toString()}',
      //     persistant: false,
      //     bgColor: Colors.red,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 15),
      //   );
      // });
      // debug(e);
    }
  }
}
