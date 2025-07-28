import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jothidam/controllers/account_setup_controller.dart';
import 'package:jothidam/utilities/colorconstant.dart';
import 'package:jothidam/utilities/customWidgets/customAppBarBg.dart';
import 'package:jothidam/utilities/dimensions.dart';
import 'package:jothidam/utilities/fontsizes.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/views/dashboard/dashboard_screen.dart';
import 'package:table_calendar/table_calendar.dart';
import '../controllers/manage_availability_controller.dart';
import '../utilities/customWidgets/customButtonGradient.dart';
import '../utilities/scaffold_messenger.dart';
import 'accountSetup/components/avalaibility_card.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ManageAvailabilityScreen extends StatelessWidget {
  ManageAvailabilityScreen({super.key});
  final ManageAvailabilityController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CustomHeader(
            title: 'Set-up Availability',
            onBackPressed: () {
              context.pop();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => controller.showFullScreenCalendar(context),
                  child: GetBuilder<ManageAvailabilityController>(
                    id: 'focusedDate', // Updating the date display
                    builder: (controller) {
                      return Text(
                        DateFormat.yMMMM().format(controller.focusedDate.value),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 100,
            child: GetBuilder<ManageAvailabilityController>(
              id: 'weekSelector', // Updating the weekly view selector
              builder: (controller) {
                return PageView.builder(
                  controller: controller.pageController.value,
                  onPageChanged: (index) {
                    controller.jumpToWeek(index);
                  },
                  itemBuilder: (context, index) {
                    DateTime startOfWeek = controller
                        .startOfWeek(controller.firstDay.value)
                        .add(Duration(days: index * 7));
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(7, (dayIndex) {
                          DateTime day = startOfWeek.add(Duration(days: dayIndex));
                          bool isPast = day.isBefore(DateTime.now()) ||
                              (isSameDay(day, DateTime.now()) && DateTime.now().hour >= 23);
                          bool isToday = isSameDay(day, DateTime.now());
                          bool isSelectedDay = isSameDay(day, controller.selectedDate.value);
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (!isPast) {
                                  controller.selectDate(day);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: isSelectedDay
                                      ? const LinearGradient(
                                          colors: AppColors.kAppGradient,
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(DateFormat.E().format(day),
                                        style: FontSize.txt10_500.copyWith(
                                          color: isSelectedDay
                                              ? AppColors.kWhite
                                              : AppColors.kGraphite,
                                        )),
                                    const SizedBox(height: 5),
                                    Text(
                                      DateFormat.d().format(day),
                                      style: FontSize.txt14_600.copyWith(
                                        color: isSelectedDay ? AppColors.kWhite : AppColors.kBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Expanded(
            child: GetBuilder<ManageAvailabilityController>(
              id: 'AvailabilityDayCard', // Updating only the availability cards
              builder: (controller) {
                return ListView(
                  padding: EdgeInsets.zero,
                  children: controller.availabilityList.map((availability) {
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
                  vertical: Dimensions.PADDING_SIZE_16, horizontal: Dimensions.PADDING_SIZE_16),
              child: CustomButtonGradient(
                isLoader: controller.isLoading,
                onTap: () {
                  // Save the availability list and navigate back
                  controller.saveAvailability(context, controller.userModel); // Handle saving logic
                },
                text: AppLocalizations.of(context)!.save,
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
