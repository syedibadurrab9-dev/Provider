import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/dimensions.dart';
import '../../controllers/dashboard_controller.dart';

import 'component/drawer_screen.dart';
import 'component/header_graph.dart';
import 'component/wallet_graph.dart';

class DashboardScreen extends StatelessWidget {
  final DashboardController cont = Get.find();
  DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      init: DashboardController(),
      builder: (controller) {
        controller.setDrawerMaxWidth(MediaQuery.of(context).size.width);
        return Scaffold(
          body: Stack(
            children: [
              DrawerScreen(),
              Obx(() {
                // Use Obx to reactively rebuild the drawer
                return Transform(
                  transform: Matrix4.identity()
                    ..translate(controller.slide.value)
                    ..scale(controller.scale.value),
                  alignment: Alignment.centerLeft,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                        controller.animationController.value * 30), // Rounded borders
                    child: MainContent(toggleDrawer: controller.toggleDrawer),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class MainContent extends StatelessWidget {
  final VoidCallback toggleDrawer;

  MainContent({required this.toggleDrawer});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        color: AppColors.kWhite,
        child: Column(
          children: [
            WalletHeader(),
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.kWhite,
              child: WalletGraph(),
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_16)),
            InfoSection(),
            const Padding(padding: EdgeInsets.symmetric(vertical: Dimensions.PADDING_SIZE_16)),
          ],
        ),
      ),
    );
  }
}

// Reusable widget for displaying information tiles
