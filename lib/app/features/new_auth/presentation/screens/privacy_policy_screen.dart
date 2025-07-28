import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Column(
        children: [
          CustomHeader(
            title: 'Privacy Policy',
          ),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              thickness: 8.0,
              radius: Radius.circular(10),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  '''Privacy Policy for Jothidam
Last Updated: January 30, 2025
1. Introduction
This Privacy Policy explains how Jothidam ("we," "our," or "us") collects, uses, and protects your personal information when you use our mobile application (the "App"). We are committed to protecting your privacy and handling your data in an open and transparent manner.
2. Information We Collect
2.1 Personal Information

Name
Email address
Phone number
Country of residence
Preferred language
Professional experience and qualifications
Profile picture (if provided)
Authentication data when using Facebook or Google sign-in

2.2 Technical Information

Device information (model, operating system)
IP address
Device identifiers
App usage statistics
Call logs and duration
Performance data

2.3 Payment Information

Payment method details
Transaction history
Wallet balance
Stripe payment tokens

2.4 Communication Data

Call metadata (time, duration, participants)
Files shared during calls
Appointment schedules
Chat messages (if applicable)

3. How We Use Your Information
3.1 Primary Purposes

To provide video and audio calling services
To process payments and maintain your wallet
To authenticate your identity
To schedule and manage appointments
To improve our services
To provide customer support

3.2 Additional Uses

Service optimization
Analytics and performance monitoring
Fraud prevention
Legal compliance
Communication about service updates

4. Data Storage and Security
4.1 Storage Location

Data is stored on secure servers in [specify locations]
We use Firebase and Azure B2C for data management

4.2 Security Measures

Encryption of data in transit and at rest
Regular security audits
Access controls and authentication
Secure payment processing through Stripe

5. Data Sharing and Third-Party Services
5.1 We Share Data With

Azure B2C for identity management
Stripe for payment processing
Google and Facebook for authentication
Firebase for app functionality
Analytics services

5.2 Third-Party Privacy Policies
Links to privacy policies of third-party service providers:

Stripe
Google
Facebook
Azure
Firebase

6. International Data Transfers
We operate in India, Canada, Sri Lanka, and Singapore. Your data may be processed in any of these countries, subject to applicable data protection laws.
7. Your Data Rights
7.1 You Have the Right To

Access your personal data
Correct inaccurate data
Request data deletion
Export your data
Restrict processing
Object to processing

7.2 Exercise Your Rights
Contact us at [Contact Email] to exercise these rights.
8. Data Retention

Account information: Retained while account is active
Payment information: As required by law
Communication data: [Specify retention period]
Technical logs: [Specify retention period]

9. Children's Privacy
Our services are not intended for users under 18. We do not knowingly collect information from children.
10. Cookies and Tracking
We use:

Session cookies for authentication
Analytics cookies for performance monitoring
Functional cookies for user preferences

11. Changes to Privacy Policy

We may update this policy periodically
Significant changes will be notified through the App
Continued use after changes implies acceptance

12. Contact Information
For privacy-related inquiries:

Email: [Your Email]
Address: [Your Address]
Phone: [Your Phone]

13. Legal Basis for Processing
13.1 We Process Data Based On

Contract performance
Legal obligations
Legitimate interests
Your consent

14. Specific Regional Rights
14.1 For Indian Users
[Specific Indian data protection requirements]
14.2 For Canadian Users
Rights under PIPEDA
14.3 For Singapore Users
Rights under PDPA
14.4 For Sri Lankan Users
[Specific Sri Lankan data protection requirements]
15. Data Protection Officer
Our Data Protection Officer can be contacted at jothidam@abc.com  ''',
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
