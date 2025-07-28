import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            // Row(
            //   children: [
            //     gradientCheck(controller.isChecked, () {
            //       controller.isChecked.value =
            //           !controller.isChecked.value;
            //       controller.update(['terms&condition']);
            //       // Optional: Do something when the checkbox is toggled
            //     }, ''),
            //     const SizedBox(width: 10),
            //     Flexible(
            //       child: RichText(
            //         text: TextSpan(
            //           style: FontSize.txt12_600
            //               .copyWith(color: AppColors.kBlack),
            //           // Default text style
            //           children: <TextSpan>[
            //             const TextSpan(
            //                 text: 'By tapping agree, you agree to our '),
            //             TextSpan(
            //               text: 'Terms & Conditions',
            //               style: FontSize.txt12_600
            //                   .copyWith(color: AppColors.kBlack),
            //               recognizer: TapGestureRecognizer()
            //                 ..onTap = () {
            //                   // Code to open Terms & Conditions
            //                 },
            //             ),
            //             const TextSpan(text: ' and '),
            //             TextSpan(
            //               text: 'Privacy Policy',
            //               style: FontSize.txt12_600
            //                   .copyWith(color: AppColors.kBlack),

            //               // style: FontSize.txt12_600.copyWith(color: AppColors.kRoyalBlue),
            //               recognizer: TapGestureRecognizer()
            //                 ..onTap = () {
            //                   // Code to open Privacy Policy
            //                 },
            //             ),
            //             const TextSpan(text: '.'),
            //           ],
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
            const SizedBox(height: 10),

            CustomButtonGradient(
              onTap: () async {
                Get.back();
              },
              text: 'Acknowledged',
              vertical: 15,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                      colors: AppColors.kDashboardGradient,
                      stops: [0, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight)),
              textColor: AppColors.kWhite,
            )
          ],
        ),
      ),
    );
  }
}
