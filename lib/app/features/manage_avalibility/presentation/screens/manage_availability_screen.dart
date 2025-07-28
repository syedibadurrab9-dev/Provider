import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/config/dimensions.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../controllers/manage_availability_controller.dart';
import '../../../../core/widgets/customButtonGradient.dart';
import '../../../../config/cache/account_setup_1/presentation/widgets/avalaibility_card.dart';

class ManageAvailabilityScreen extends StatelessWidget {
  ManageAvailabilityScreen({super.key});

  final ManageAvailabilityController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: const Size(double.infinity, 150),
          child: CustomHeader(
            title: 'setUpAvailability'.tr,
            onBackPressed: () {
              Get.back();
            },
          )),
      body: FutureBuilder(
        future: controller.getPreviousAvailabilities(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData) {
            return Column(
              children: [
                // Padding(
                //   padding: const EdgeInsets.symmetric(
                //       vertical: 16.0, horizontal: 16.0),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.center,
                //     children: [
                //       GestureDetector(
                //         onTap: () => controller.showFullScreenCalendar(context),
                //         child: GetBuilder<ManageAvailabilityController>(
                //           id: 'focusedDate', // Updating the date display
                //           builder: (controller) {
                //             return Text(
                //               DateFormat.yMMMM()
                //                   .format(controller.focusedDate.value),
                //               style: const TextStyle(
                //                   fontSize: 18, fontWeight: FontWeight.bold),
                //             );
                //           },
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                // SizedBox(
                //   height: 100,
                //   child: GetBuilder<ManageAvailabilityController>(
                //     id: 'weekSelector', // Updating the weekly view selector
                //     builder: (controller) {
                //       return PageView.builder(
                //         controller: controller.pageController.value,
                //         onPageChanged: (index) {
                //           controller.jumpToWeek(index);
                //         },
                //         itemBuilder: (context, index) {
                //           DateTime startOfWeek = controller
                //               .startOfWeek(controller.firstDay.value)
                //               .add(Duration(days: index * 7));
                //           return Padding(
                //             padding: const EdgeInsets.symmetric(
                //                 vertical: 10, horizontal: 8),
                //             child: Row(
                //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                //               children: List.generate(7, (dayIndex) {
                //                 DateTime day =
                //                     startOfWeek.add(Duration(days: dayIndex));
                //                 bool isPast = day.isBefore(DateTime.now()) ||
                //                     (isSameDay(day, DateTime.now()) &&
                //                         DateTime.now().hour >= 23);

                //                 bool isSelectedDay = isSameDay(
                //                     day, controller.selectedDate.value);
                //                 return Expanded(
                //                   child: GestureDetector(
                //                     onTap: () {
                //                       if (!isPast) {
                //                         controller.selectDate(day);
                //                       }
                //                     },
                //                     child: Container(
                //                       decoration: BoxDecoration(
                //                         gradient: isSelectedDay
                //                             ? const LinearGradient(
                //                                 colors: AppColors.kAppGradient,
                //                                 begin: Alignment.centerLeft,
                //                                 end: Alignment.centerRight,
                //                               )
                //                             : null,
                //                         borderRadius: BorderRadius.circular(18),
                //                       ),
                //                       padding: const EdgeInsets.symmetric(
                //                           vertical: 10, horizontal: 2),
                //                       child: Column(
                //                         mainAxisAlignment:
                //                             MainAxisAlignment.center,
                //                         children: [
                //                           Text(DateFormat.E().format(day),
                //                               style:
                //                                   FontSize.txt10_500.copyWith(
                //                                 color: isSelectedDay
                //                                     ? AppColors.kWhite
                //                                     : AppColors.kGraphite,
                //                               )),
                //                           const SizedBox(height: 5),
                //                           Text(
                //                             DateFormat.d().format(day),
                //                             style: FontSize.txt14_600.copyWith(
                //                               color: isSelectedDay
                //                                   ? AppColors.kWhite
                //                                   : AppColors.kBlack,
                //                             ),
                //                           ),
                //                         ],
                //                       ),
                //                     ),
                //                   ),
                //                 );
                //               }),
                //             ),
                //           );
                //         },
                //       );
                //     },
                //   ),
                // ),
                Expanded(
                  child: GetBuilder<ManageAvailabilityController>(
                    id: 'AvailabilityDayCard', // Updating only the availability cards
                    builder: (controller) {
                      return ListView(
                        padding: EdgeInsets.zero,
                        children:
                            controller.availabilityList.map((availability) {
                          return AvailabilityDayCard(
                            availability: availability,
                            controller: controller,
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            );
          }
          return Center(
            child: LoadingAnimationWidget.flickr(
                leftDotColor: AppColors.kRoyalBlue,
                rightDotColor: AppColors.kBlue,
                size: 40),
          );
        },
      ),
      bottomNavigationBar: buildBottomNavBar(context),
    );
  }

  Widget buildBottomNavBar(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GetBuilder<ManageAvailabilityController>(
          id: 'saveButton',
          // Updating the save button
          builder: (controller) {
            return Container(
              padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.PADDING_SIZE_16,
                  horizontal: Dimensions.PADDING_SIZE_16),
              child: CustomButtonGradient(
                isLoader: controller.isLoading,
                onTap: () {
                  // Save the availability list and navigate back
                  controller.saveAvailability(
                      context,
                      controller
                          .userModel); // Handle saving logic //? previous logic
                  // controller.updateNewAvailabilitiesToAPI();
                },
                text: 'save'.tr,
                vertical: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                      colors: AppColors.kDashboardGradient,
                      stops: [0, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                textColor: AppColors.kWhite,
              ),
            );
          },
        ),
      ],
    );
  }
}
