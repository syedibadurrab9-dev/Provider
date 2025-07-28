import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:jothidam/app/config/cache/support/presentation/screens/faq_screen.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/config/cache/support/presentation/controllers/contact_support_controller.dart';
import 'package:store_redirect/store_redirect.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isEnglishSelected =
        Get.find<DashboardController>().isEnglishSelected.value;
    final controller = Get.put(ContactSupportController());
    return Scaffold(
      backgroundColor: const Color.fromARGB(249, 255, 255, 255),
      appBar: PreferredSize(
        preferredSize: const Size(double.infinity, 150),
        child: CustomHeader(title: 'support'.tr),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // SizedBox(
              //   height: Get.mediaQuery.size.height * 0.25,
              //   child: GridView.builder(
              //     itemCount: controller.headers.length,
              //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              //       crossAxisSpacing: 10,
              //       crossAxisCount: 2,
              //       childAspectRatio: isEnglishSelected ? 1 / 1 : 1 / 1.3,
              //     ),
              //     itemBuilder: (context, index) {
              //       return InkWell(
              //         onTap: () {
              //           // if (index == 0) {
              //           //   final Uri phoneLauncher =
              //           //       Uri(scheme: 'tel', path: '1234567890');
              //           //   launchUrl(phoneLauncher);
              //           // }
              //           // if (index == 0) {
              //           //   log('Tapped mail us');
              //           //   final Uri emailLaunchUri = Uri(
              //           //     scheme: 'mailto',
              //           //     path: 'support@perurinc.ca',
              //           //   );
              //           //   launchUrl(emailLaunchUri);
              //           // }
              //         },
              //         child: Container(
              //           decoration: BoxDecoration(
              //             color: AppColors.kWhite,
              //             borderRadius: BorderRadiusDirectional.circular(15),
              //           ),
              //           child: Center(
              //             child: Column(
              //               mainAxisSize: MainAxisSize.min,
              //               children: [
              //                 SizedBox(
              //                   height: 70,
              //                   width: 70,
              //                   child: Image.asset(
              //                     controller.headers[index].imagePath,
              //                   ),
              //                 ),
              //                 const SizedBox(height: 10),
              //                 Text(
              //                   textAlign: TextAlign.center,
              //                   isEnglishSelected
              //                       ? controller.headers[index].title
              //                       : controller.headersTamil[index].title,
              //                   style: const TextStyle(
              //                     fontWeight: FontWeight.bold,
              //                     fontSize: 16,
              //                     fontFamily: 'Montserrat',
              //                   ),
              //                 ),
              //                 SizedBox(height: isEnglishSelected ? 10 : 15),
              //                 Text(
              //                   textAlign: TextAlign.center,
              //                   isEnglishSelected
              //                       ? controller.headers[index].subtitle
              //                       : controller.headersTamil[index].subtitle,
              //                   style: const TextStyle(
              //                     fontWeight: FontWeight.w500,
              //                     color: Color.fromRGBO(112, 112, 112, 1),
              //                     fontSize: 14,
              //                     fontFamily: 'Montserrat',
              //                   ),
              //                 ),
              //               ],
              //             ),
              //           ),
              //         ),
              //       );
              //     },
              //   ),
              // ),
              // SizedBox(
              //   height: isEnglishSelected ? 10 : 35,
              // ),
              // Option 1
              GestureDetector(
                onTap: () {
                  log('Tapped mail us');
                  final Uri emailLaunchUri = Uri(
                    scheme: 'mailto',
                    path: 'support@perurinc.ca',
                  );
                  launchUrl(emailLaunchUri);
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.kWhite,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color.fromRGBO(51, 51, 153, 0.1),
                              Color.fromRGBO(0, 240, 255, 0.1),
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            controller.moreOptions[0].imagePath,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: Get.mediaQuery.size.width * 0.55,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              isEnglishSelected
                                  ? controller.moreOptions[0].title
                                  : controller.moreOptionsTamil[0].title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              textAlign: TextAlign.start,
                              isEnglishSelected
                                  ? controller.moreOptions[0].subtitle
                                  : controller.moreOptionsTamil[0].subtitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Color.fromRGBO(112, 112, 112, 1),
                                fontSize: 14,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        child: Image.asset(
                          'assets/support_screen/arrow_right.png',
                          scale: 2.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // Option 2
              InkWell(
                onTap: () {
                  // StoreRedirect.redirect(
                  //   androidAppId: "com.aarudam.provider",
                  //   iOSAppId: "com.aarudam.provider",
                  // );
                  Get.to(() => FaqScreen());
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.kWhite,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color.fromRGBO(51, 51, 153, 0.1),
                              Color.fromRGBO(0, 240, 255, 0.1),
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            controller.moreOptions[1].imagePath,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: Get.mediaQuery.size.width * 0.55,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              isEnglishSelected
                                  ? controller.moreOptions[1].title
                                  : controller.moreOptionsTamil[1].title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              textAlign: TextAlign.start,
                              isEnglishSelected
                                  ? controller.moreOptions[1].subtitle
                                  : controller.moreOptionsTamil[1].subtitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Color.fromRGBO(112, 112, 112, 1),
                                fontSize: 14,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        child: Image.asset(
                          'assets/support_screen/arrow_right.png',
                          scale: 2.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
