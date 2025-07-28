import 'dart:developer';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/controller/new_auth_controller.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/first_signup_page.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/loading_azure_singup_page.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/second_signup_page.dart';
import 'package:jothidam/app/config/cache/new_auth/presentation/widgets/third_signup_page.dart';

import 'package:webview_flutter/webview_flutter.dart';

class SignupScreen extends StatefulWidget {
  SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final newAuthController = Get.put(NewAuthController());
  @override
  void initState() {
    super.initState();
    newAuthController.loadAzurePage();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      FirstSignupPage(
        newAuthController: newAuthController,
      ),
      SecondSignupPage(newAuthController: newAuthController),
      ThirdSignupPage(newAuthController: newAuthController)
    ];
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(double.infinity, 130),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomHeader(
              title: 'Create Your Account',
              onBackPressed: () {
                // if (newAuthController.pageController.page != 0) {
                //   newAuthController.pageController.previousPage(
                //       duration: Duration(milliseconds: 1000), curve: Curves.ease);
                // }
                newAuthController.disposeWebView();
                Get.back();
              },
            ),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.center,
            //   children: [
            //     Text('Running logger...  '),
            //     CircularProgressIndicator(
            //       strokeAlign: -5,
            //       strokeCap: StrokeCap.round,
            //     )
            //   ],
            // )
          ],
        ),
      ),
      body: Obx(
        () => Container(
            height: double.maxFinite,
            width: double.maxFinite,
            decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(
                    'assets/png/dashboardBg.png',
                  ),
                  fit: BoxFit.cover),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: !newAuthController.isAzureSignUpPageLoaded.value
                  ? LoadingAzureSingupPage(newAuthController: newAuthController)
                  : Column(
                      children: [
                        Flexible(
                          child: PageView(
                            controller: newAuthController.pageController,
                            children: pages,
                            onPageChanged: (index) {
                              log('New page index $index');
                            },
                            physics: const NeverScrollableScrollPhysics(),
                          ),
                        ),
                        SizedBox(
                            height: 0.5,
                            width: 0.5,
                            child: Opacity(
                              opacity: 0,
                              child: WebViewWidget(
                                  controller: newAuthController.controller!),
                            ))
                      ],
                    ),
            )),
      ),
    );
  }
}
