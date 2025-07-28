import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/utilities/images.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../controllers/my_meetings_controller.dart';
import '../../utilities/colorconstant.dart';
import '../../utilities/customWidgets/customAppBarBg.dart';
import '../../utilities/fontsizes.dart';
import 'component/pop_up_meeting.dart';

class MyMeetingsPage extends StatelessWidget {
  final MyMeetingsController controller = Get.put(MyMeetingsController());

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
          // Date Display and Dropdown Calendar Trigger
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => controller.showFullScreenCalendar(context),
                  child: GetBuilder<MyMeetingsController>(
                    id: 'focusedDate',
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

          // Week Selector with PageView
          Container(height: 100, child: _buildTopWeekSelector()),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.black54), // Calendar icon
                const SizedBox(width: 8),
                const Text(
                  "Available",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                GetBuilder<MyMeetingsController>(
                  id: 'availabilitySwitch',
                  builder: (controller) {
                    return Transform.scale(
                      scale: 0.9,
                      child: Switch(
                        value: controller.isAvailable.value,
                        inactiveThumbColor: AppColors.kGrey,
                        inactiveTrackColor: AppColors.kBlue,
                        onChanged: (value) {
                          controller.toggleAvailability(value);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Divider
          const Divider(),

          // Total number of meetings
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: GetBuilder<MyMeetingsController>(
              id: 'meetingList',
              builder: (controller) {
                // Use the selected date to get the key
                final dateKey = DateFormat('yyyy-MM-dd').format(controller.selectedDate.value);
                // Get the meetings for the selected date
                final meetingsForDate = controller.meetings[dateKey] ?? [];
                final totalMeetings = meetingsForDate.length;

                return Text(
                  "$totalMeetings meetings today",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: _buildMeetingList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopWeekSelector() {
    return GetBuilder<MyMeetingsController>(
      id: 'weekSelector',
      builder: (controller) {
        return PageView.builder(
          controller: controller.pageController.value,
          onPageChanged: (index) {
            controller.jumpToWeek(index);
          },
          itemBuilder: (context, index) {
            DateTime startOfWeek =
                controller.startOfWeek(controller.focusedDate.value).add(Duration(days: index * 7));

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (dayIndex) {
                  DateTime day = startOfWeek.add(Duration(days: dayIndex));
                  bool isSelectedDay = isSameDay(day, controller.selectedDate.value);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(day);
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
                                  color: isSelectedDay ? AppColors.kWhite : AppColors.kGraphite,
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
    );
  }

  Widget _buildMeetingList() {
    return GetBuilder<MyMeetingsController>(
      id: 'meetings',
      builder: (controller) {
        // Use DateFormat to match the keys in the meetings map
        final dateKey = DateFormat('yyyy-MM-dd').format(controller.selectedDate.value);

        // Retrieve the list of meetings for the selected date
        final meetings = controller.meetings[dateKey] ?? [];

        return ListView.builder(
          itemCount: meetings.length,
          itemBuilder: (context, index) {
            final meeting = meetings[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: _buildMeetingCard(meeting.name, meeting.time, context),
            );
          },
        );
      },
    );
  }

  Widget _buildMeetingCard(String name, String time, BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            backgroundImage: AssetImage(ImagesPng.profilePlaceholder),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(time, style: TextStyle(fontSize: 12)),
            ],
          ),
          Spacer(),
          IconButton(
            icon: Icon(Icons.check_circle, color: Colors.green),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return MeetingDetailsPopup();
                },
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.cancel, color: Colors.red),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
