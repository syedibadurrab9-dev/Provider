import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';
import 'package:jothidam/app/config/fontsizes.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/config/cache/auth/presentation/widgets/gradient_text.dart';

import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/features/dashboard/presentation/screens/drawer_screen.dart';
import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';
import 'package:jothidam/app/config/cache/profile/presentation/controllers/profile_cotroller.dart';
import 'package:jothidam/app/config/cache/support/presentation/screens/contact_support_screen.dart';
import 'package:jothidam/app/features/wallet/presentation/screens/my_wallet_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DashboardScreen extends GetWidget<DashboardController> {
  const DashboardScreen({super.key});

  void exitapp() async {
    Get.back();
    await Future.delayed(const Duration(milliseconds: 500));
    SystemNavigator.pop(); // doing this to just closing the app
    //exit(0); //this will be used to force close the app
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'dashboard',
      init: DashboardController(),
      builder: (controller) {
        controller.setDrawerMaxWidth(MediaQuery.of(context).size.width);
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (controller.isDrawerOpened) {
              controller.toggleDrawer();
            } else {
              Get.dialog(DialogPopup(
                onConfirm: exitapp,
                text: 'areYouSureExitApp'.tr,
              ));
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                const DrawerScreen(),
                Obx(() {
                  // Use Obx to reactively rebuild the drawer
                  return Transform(
                    transform: Matrix4.identity()
                      ..translate(controller.slide.value)
                      ..scale(controller.scale.value),
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                          controller.animationController.value * 30),
                      // Rounded borders
                      child: MainContent(toggleDrawer: controller.toggleDrawer),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class MainContent extends StatelessWidget {
  final DashboardController controller = Get.find();
  final VoidCallback toggleDrawer;
  MainContent({super.key, required this.toggleDrawer});

  @override
  Widget build(BuildContext context) {
    log('Token : ${GetStorage().read('TokenData')}');
    controller.startSignalr();
    controller.getInitialProviderAvailability();

    return Scaffold(
      backgroundColor: const Color.fromARGB(248, 255, 255, 255),
      appBar: PreferredSize(
        preferredSize: const Size(double.infinity, 130),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.PADDING_SIZE_8,
              vertical: Dimensions.PADDING_SIZE_10),
          height: 130,
          width: double.infinity,
          decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(
                    ImagesPng.appBarBg,
                  ),
                  fit: BoxFit.cover)),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: controller.isEnglishSelected.value
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  buildDrawerIcon(controller),
                  buildUserName(controller),
                  const Spacer(),
                  buildMoreOptions()
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Text(
              'exploreByCategory'.tr,
              style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Colors.black),
            ),
          ),
          buildCategories(controller),
          const SizedBox(
            height: 10,
          ),
          if (Get.find<DashboardController>().validateYoutubeLink(
              Get.find<DashboardController>().userModel.youtubeLink))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Row(
                children: [
                  SizedBox(
                    width: Get.mediaQuery.size.width * 0.5,
                    child: Text(
                      'Your Videos',
                      style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.black),
                    ),
                  ),
                  // const Spacer(),
                  // Container(
                  //   width: !controller.isEnglishSelected.value
                  //       ? Get.mediaQuery.size.width * 0.3
                  //       : null,
                  //   margin: const EdgeInsets.only(right: 5),
                  //   child: GradientText(
                  //     "viewAll".tr,
                  //     style: FontSize.txt14_700,
                  //     gradient: const LinearGradient(
                  //       colors: AppColors.kAppGradient,
                  //       stops: [0, 1],
                  //       begin: Alignment.topLeft,
                  //       end: Alignment.bottomRight,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          // buildVlogList(context),
          if (Get.find<DashboardController>().validateYoutubeLink(
              Get.find<DashboardController>().userModel.youtubeLink))
            GestureDetector(
              onTap: () async {
                final controller = WebViewController();
                controller.loadRequest(Uri.parse(
                    '${Get.find<DashboardController>().userModel.youtubeLink}'));
                controller.setJavaScriptMode(JavaScriptMode.unrestricted);
                controller.setNavigationDelegate(
                  NavigationDelegate(
                    onPageStarted: (url) async {
                      log('Page started loading: $url');
                      if (url.contains('intent:/')) {
                        Get.back();
                        NavigationDecision.prevent;
                        // Navigator.of(context).pop();
                        final uri = Uri.parse(url);
                        final intentUrl =
                            uri.toString().replaceAll('intent://', 'https://');
                        log('Intent URL: $intentUrl');
                        Future.delayed(Duration(seconds: 1));
                        await launchUrl(Uri.parse(intentUrl));
                      }
                    },
                    onPageFinished: (url) {
                      log('Page finished loading: $url');
                    },
                  ),
                );
                controller.setBackgroundColor(Colors.transparent);
                Get.dialog(Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  child: Container(
                      decoration: BoxDecoration(
                        // gradient: LinearGradient(
                        //     colors: [
                        //       AppColors.kAppGradient[0].withOpacity(0.3),
                        //       AppColors.kAppGradient[1].withOpacity(0.3)
                        //     ],
                        //     begin: Alignment.topLeft,
                        //     end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            strokeAlign: 4,
                            strokeWidth: 7,
                            strokeCap: StrokeCap.round,
                            color: Colors.white,
                          ),
                          ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: WebViewWidget(controller: controller)),
                        ],
                      )),
                ));
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 15),
                height: 220,
                width: double.maxFinite,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(colors: [
                    AppColors.kAppGradient[0],
                    AppColors.kAppGradient[1]
                  ], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: controller.youtubeThumbnailLink != null
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                                controller.youtubeThumbnailLink!,
                                fit: BoxFit.cover,
                                width: double.maxFinite,
                                height: 220),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(70),
                              child: Image.asset(
                                'assets/dashboard/youtube_icon.png',
                                fit: BoxFit.contain,
                                width: double.maxFinite,
                                height: 220,
                              ),
                            ),
                          )
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(50),
                        child: Image.asset(
                          'assets/dashboard/youtube_icon.png',
                          fit: BoxFit.contain,
                          width: double.maxFinite,
                          height: 220,
                        ),
                      ),
              ),
            )
        ],
      )),
    );
  }
}

Widget buildVlogList(BuildContext context) {
  return SizedBox(
    height: 240,
    width: MediaQuery.of(context).size.width,
    child: ListView.builder(
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 7),
          width: 220,
          child: Column(
            children: [
              Container(
                height: 150,
                width: 220,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15)),
                  child: Image.asset(
                    'assets/dashboard/blog.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'loremIpsum'.tr,
                  style: const TextStyle(
                      fontFamily: 'Montserrat', fontWeight: FontWeight.w400),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Komal Puranik',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                          fontSize: 10,
                          color: Color.fromRGBO(112, 112, 112, 1)),
                    ),
                    Text(
                      '24 May 2024',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                          fontSize: 10,
                          color: Color.fromRGBO(112, 112, 112, 1)),
                    )
                  ],
                ),
              )
            ],
          ),
        );
      },
    ),
  );
}

Widget buildCategories(DashboardController controller) {
  return SizedBox(
    width: double.infinity,
    height: Get.mediaQuery.size.height * 0.32,
    child: GridView.builder(
      itemCount: controller.dashboardOptions.length,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio:
              controller.isEnglishSelected.value ? 1 / 1 : 1 / 1.3,
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10),
      itemBuilder: (context, index) {
        bool isEnglish = controller.isEnglishSelected.value;
        return GestureDetector(
          onTap: () {
            if (index == 4) {
              ProfileController cont = Get.find();
              cont.initializeData();
            }
            controller.dashboardOptions[index].onTap();
          },
          child: Container(
            width: 100,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10), color: Colors.white),
            child: Center(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  controller.dashboardOptions[index].imagePath,
                  height: 40,
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    isEnglish
                        ? controller.dashboardOptions[index].name
                        : controller.dashboardOptionsTamil[index].name,
                    softWrap: true,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.black,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600),
                  ),
                )
              ],
            )),
          ),
        );
      },
    ),
  );
}

Widget buildMoreOptions() {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        height: 43,
        width: 43,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
        child: IconButton(
            onPressed: () {
              Get.to(() => const MeetingsScreen());
            },
            icon: Image.asset(
              'assets/dashboard/Calendar.png',
            )),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        height: 43,
        width: 43,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
        child: IconButton(
            onPressed: () {
              Get.to(() => const MyWalletScreen());
            },
            icon: Image.asset(
              'assets/dashboard/wallet.png',
            )),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        height: 43,
        width: 43,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
        child: IconButton(
            onPressed: () {
              Get.to(() => const ContactSupportScreen());
            },
            icon: Image.asset(
              'assets/dashboard/customer-support.png',
            )),
      ),
    ],
  );
}

Widget buildUserName(DashboardController controller) {
  return Container(
    width: !controller.isEnglishSelected.value ? 100 : null,
    margin: const EdgeInsets.only(left: 15),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${'hi'.tr}, ${controller.userModel.name ?? 'Provider'}',
          style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w600,
              color: AppColors.kWhite,
              fontSize: 16),
        ),
        Text(
          '${'good'.tr} ${DatetimeFormatter.getTimeOfDay()}!',
          style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w400,
              color: AppColors.kWhite,
              fontSize: 13),
        )
      ],
    ),
  );
}

Widget buildDrawerIcon(DashboardController controller) {
  return Container(
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
    padding: const EdgeInsets.all(5),
    margin: const EdgeInsets.only(left: 10),
    height: 45,
    width: 45,
    child: IconButton(
      icon: Image.asset('assets/dashboard/hamburger-menu.png',
          color: Colors.white),
      onPressed: () {
        controller.toggleDrawer();
      },
    ),
  );
}
