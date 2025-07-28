import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/features/meetings/data/model/meeting.dart';
import 'package:jothidam/app/features/meetings/domain/converter/int_to_month_coverter.dart';
import 'package:jothidam/app/features/meetings/presentation/widgets/custom_meeting_status.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:table_calendar/table_calendar.dart';

import '../controllers/my_meetings_controller.dart';
import '../../../../config/colorconstant.dart';
import '../../../../core/widgets/customAppBarBg.dart';
import '../../../../config/fontsizes.dart';
import '../widgets/meeting_detail_popup.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  void refreshPage() {
    setState(() {});
  }

  final MyMeetingsController controller = Get.put(MyMeetingsController());

  @override
  Widget build(BuildContext context) {
    controller.meetingsForDateTime.value = controller.gotMeetings;
    controller.selectedDate.value = DateTime.now();
    controller.showingMonth.value =
        DatetimeFormatter.getMonthName(DateTime.now().month);
    controller.showingYear.value = DateTime.now().year.toString();
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size(double.infinity, 150),
        child: CustomHeader(
          title: 'myMeetings'.tr,
          onBackPressed: () {
            Get.back();
          },
        ),
      ),
      body: FutureBuilder(
        future: controller.getAllAppointments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              children: [
                // Date Display and Dropdown Calendar Trigger
                Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 16.0, horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => controller.showFullScreenCalendar(context),
                        child: GetBuilder<MyMeetingsController>(
                          id: 'focusedDate',
                          builder: (controller) {
                            return Text(
                              '${controller.showingMonth.value} ${controller.showingYear.value}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Week Selector with PageView
                SizedBox(height: 100, child: _buildTopWeekSelector()),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.black54),
                      const SizedBox(width: 8),
                      Text(
                        'available'.tr,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      GetBuilder<MyMeetingsController>(
                        id: 'availabilitySwitch',
                        builder: (controller) {
                          return Transform.scale(
                              scale: 0.9,
                              child: Row(
                                children: [
                                  // if (controller
                                  //     .changingAvailabilityStatus.value)
                                  //   const CircularProgressIndicator(
                                  //     strokeCap: StrokeCap.round,
                                  //     strokeAlign: -5,
                                  //   ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Switch(
                                    value: controller.isAvailable.value,
                                    inactiveThumbColor: AppColors.kGrey,
                                    inactiveTrackColor: AppColors.kBlue,
                                    onChanged: (value) {
                                      controller.toggleAvailability(value);
                                    },
                                  ),
                                ],
                              ));
                        },
                      ),
                    ],
                  ),
                ),

                const Divider(),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 16.0),
                  child: GetBuilder<MyMeetingsController>(
                    id: 'meetingList',
                    builder: (controller) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: refreshPage,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.refresh),
                                const SizedBox(
                                  width: 5,
                                ),
                                Text(
                                  controller.gotMeetings.length ==
                                          controller.meetingsForDateTime.length
                                      ? "${controller.gotMeetings.length} ${'totalMeetings'.tr}"
                                      : '${controller.meetingsForDateTime.length} meetings for ${controller.selectedDate.value.day}/${controller.selectedDate.value.month}/${controller.selectedDate.value.year}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          controller.gotMeetings.length >
                                  controller.meetingsForDateTime.length
                              ? TextButton.icon(
                                  onPressed: refreshPage,
                                  label: Text('showAll'.tr),
                                  icon: const Icon(Icons.refresh),
                                )
                              : const SizedBox.shrink()
                        ],
                      );
                    },
                  ),
                ),

                controller.gotMeetings.isNotEmpty
                    ? Expanded(
                        child: _buildMeetingList(),
                      )
                    : Center(
                        child: Lottie.network(
                          height: 250,
                          'https://lottie.host/6083e1ec-0165-4caa-be51-5a30fd886706/ue4O2IU9q2.json',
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
            DateTime startOfWeek = controller
                .startOfWeek(controller.focusedDate.value)
                .add(Duration(days: index * 7));
            List<DateTime> datesToFindMoth = [];
            for (int i = 0; i < 7; i++) {
              datesToFindMoth.add(startOfWeek.add(Duration(days: i + 1)));
            }
            controller.findMonthFromDates(datesToFindMoth);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (dayIndex) {
                  DateTime day = startOfWeek.add(Duration(days: dayIndex));
                  bool isSelectedDay =
                      isSameDay(day, controller.selectedDate.value);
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
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 2),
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
                                color: isSelectedDay
                                    ? AppColors.kWhite
                                    : AppColors.kBlack,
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
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: controller.meetingsForDateTime.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: _buildMeetingCard(
                  controller.meetingsForDateTime[index], context, refreshPage),
            );
          },
        );
      },
    );
  }

  Widget _buildMeetingCard(
      Meeting meeting, BuildContext context, VoidCallback onSuccess) {
    final dateTime =
        DateTime.parse(meeting.appointmentDate ?? DateTime.now().toString());
    final month = MonthConverter.monthNumberToName(dateTime.month);
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) {
            return MeetingDetailsPopup(
              meeting: meeting,
              onSuccess: refreshPage,
              isAlreadyAccepted: meeting.status == 'Accepted' ? true : false,
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundImage: meeting.consumerPictureUrl == null ||
                      meeting.consumerPictureUrl == ''
                  ? const AssetImage(ImagesPng.profilePlaceholder)
                  : CachedNetworkImageProvider(meeting.consumerPictureUrl!),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meeting.consumerName ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(
                  width: Get.mediaQuery.size.width * 0.5,
                  child: Text(
                      '${dateTime.day} $month ${dateTime.year} ● ${DatetimeFormatter.convertHourToAmPm(int.parse(meeting.start!.split(':')[0]))}:${meeting.start!.split(":")[1]} ${DatetimeFormatter.checkAmPm(int.parse(meeting.start!.split(':')[0]))} - ${DatetimeFormatter.convertHourToAmPm(int.parse(meeting.end!.split(':')[0]))}:${meeting.end!.split(":")[1]} ${DatetimeFormatter.checkAmPm(int.parse(meeting.end!.split(':')[0]))}',
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const Spacer(),
            //? Previous buttons
            CustomMeetingStatus(
              status: meeting.status == 'NewTimeProposed'
                  ? 'New Time Proposed'
                  : meeting.status ?? '',
            )
          ],
        ),
      ),
    );
  }
}
