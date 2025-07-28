import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:jothidam/app/features/meetings/data/model/custom_dateTime.dart';
import 'package:jothidam/app/features/meetings/data/model/meeting.dart';
import 'package:jothidam/app/features/meetings/domain/converter/int_to_month_coverter.dart';
import 'package:jothidam/app/features/meetings/domain/repo/meetings_repo.dart';
import 'package:jothidam/app/features/meetings/presentation/controllers/my_meetings_controller.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

// ignore: must_be_immutable
class MeetingDetailsPopup extends StatefulWidget {
  Meeting meeting;
  VoidCallback onSuccess;
  bool isAlreadyAccepted;

  MeetingDetailsPopup({
    super.key,
    required this.meeting,
    this.isAlreadyAccepted = false,
    required this.onSuccess,
  });

  @override
  _MeetingDetailsPopupState createState() => _MeetingDetailsPopupState();
}

class _MeetingDetailsPopupState extends State<MeetingDetailsPopup> {
  final meetingsController = Get.find<MyMeetingsController>();
  bool isUpdating = false;
  String notifyBefore = "20 mins"; // Default notify time
  TimeOfDay? proposedTime;

  void _selectNotifyBefore() async {
    // Show a dropdown or dialog to select time options
    final options = ['10 mins', '20 mins', '30 mins'];
    String? selected = await showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text("selectNotifyTime".tr),
          children: options.map((option) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(context, option),
              child: Text(option),
            );
          }).toList(),
        );
      },
    );
    if (selected != null) {
      setState(() {
        notifyBefore = selected;
      });
      // Add logic here to schedule notification
    }
  }

  void _proposeNewTime(Meeting meeting) async {
    final DateTime gotAppointmentDate =
        DateTime.parse(meeting.appointmentDate ?? DateTime.now().toString());
    DateTime? newDate = await showDatePicker(
        context: context,
        initialDate: gotAppointmentDate.add(const Duration(days: 3)),
        firstDate: gotAppointmentDate.add(const Duration(days: 3)),
        lastDate: gotAppointmentDate.add(const Duration(days: 14)));
    if (newDate != null) {
      TimeOfDay? newStartTime = await showTimePicker(
          context: context, initialTime: const TimeOfDay(hour: 9, minute: 00));
      if (newStartTime != null) {
        TimeOfDay? newEndTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(
                hour: newStartTime.hour + 1, minute: newStartTime.minute));
        if (newEndTime != null) {
          bool isValid =
              meetingsController.isTimeSlotValid(newStartTime, newEndTime);
          log('Is Slot Valid $isValid');
          if (isValid) {
            final CustomDatetime newCombinedDateTime =
                combineDateAndTime(newDate, newStartTime, newEndTime);
            log('New values : ${newCombinedDateTime.toJson()}');
            meetingsController.proposeNewTime(
                widget.meeting, newCombinedDateTime);
          } else {
            Get.closeAllSnackbars();
            Snack.show(
                title: 'error'.tr,
                snackPosition: SnackPosition.TOP,
                message: 'Invalid Time Slot',
                persistant: false,
                bgColor: Colors.red);
          }
        }
      } else {
        Get.back();
      }
    }
  }

  CustomDatetime combineDateAndTime(
      DateTime date, TimeOfDay start, TimeOfDay end) {
    return CustomDatetime(
        date: date,
        startHour: DatetimeFormatter.formatTime(start.hour.toString()),
        startMinute: DatetimeFormatter.formatTime(start.minute.toString()),
        endHour: DatetimeFormatter.formatTime(end.hour.toString()),
        endMinute: DatetimeFormatter.formatTime(end.minute.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final dateTime = DateTime.parse(
        widget.meeting.appointmentDate ?? DateTime.now().toString());
    final month = MonthConverter.monthNumberToName(dateTime.month);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      insetPadding: const EdgeInsets.all(10.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Spacer(),
                  const Text('Meeting Details',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 27,
                      width: 27,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 2, color: Colors.black)),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.asset('assets/png/cross.png'),
                      ),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 5),
            Divider(
              indent: 10,
              endIndent: 10,
              thickness: 2,
              color: Colors.grey.withOpacity(0.5),
            ),

            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: widget.meeting.consumerPictureUrl == null ||
                          widget.meeting.consumerPictureUrl == ''
                      ? const AssetImage(ImagesPng.profilePlaceholder)
                      : CachedNetworkImageProvider(
                          widget.meeting.consumerPictureUrl!),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.meeting.consumerName ?? '',
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16),
                        const SizedBox(width: 5),
                        Text('${dateTime.day} $month ${dateTime.year}'),
                      ],
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 16),
                        const SizedBox(width: 5),
                        Text(
                            '${DatetimeFormatter.convertHourToAmPm(int.parse(widget.meeting.start!.split(':')[0]))}:${widget.meeting.start!.split(":")[1]} ${DatetimeFormatter.checkAmPm(int.parse(widget.meeting.start!.split(':')[0]))} - ${DatetimeFormatter.convertHourToAmPm(int.parse(widget.meeting.end!.split(':')[0]))}:${widget.meeting.end!.split(":")[1]} ${DatetimeFormatter.checkAmPm(int.parse(widget.meeting.end!.split(':')[0]))}'),
                      ],
                    ),
                    Row(
                      children: [
                        if (widget.meeting.isVideo != null &&
                            widget.meeting.isVideo!)
                          Icon(Icons.videocam, size: 16),
                        if (widget.meeting.isVideo == null ||
                            !widget.meeting.isVideo!)
                          Icon(Icons.call, size: 16),
                        SizedBox(width: 5),
                        Text(
                            'Type : ${widget.meeting.isVideo != null && widget.meeting.isVideo! ? 'Video' : 'Audio'}'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            //Main buttons column
            if (widget.meeting.status == 'Pending')
              Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.notifications,
                          size: 30, color: Colors.blue),
                      const SizedBox(width: 10),
                      Text(
                        'notifyBefore'.tr,
                        style: const TextStyle(fontSize: 16.0),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _selectNotifyBefore,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            notifyBefore,
                            style: TextStyle(
                              fontSize: 14.0,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: !isUpdating
                            ? CustomButtonGradient(
                                onTap: () {
                                  if (widget.isAlreadyAccepted) {
                                    Snack.show(
                                        title: 'notAvailable'.tr,
                                        message: 'alreadyApproved'.tr,
                                        snackPosition: SnackPosition.TOP,
                                        persistant: false,
                                        duration: const Duration(seconds: 5),
                                        icon: Icons.warning);
                                    return;
                                  }
                                  setState(() {
                                    isUpdating = true;
                                  });
                                  MeetingsRepo()
                                      .updateAppointmentStatus(
                                          widget.meeting, 2)
                                      .then((value) {
                                    if (value) {
                                      Snack.show(
                                          title: 'success'.tr,
                                          message: 'meetingApproved'.tr,
                                          snackPosition: SnackPosition.TOP,
                                          persistant: false,
                                          bgColor: Colors.green);

                                      setState(() {
                                        isUpdating = false;
                                      });

                                      widget.onSuccess();
                                    } else {
                                      setState(() {
                                        isUpdating = false;
                                      });
                                      Snack.show(
                                          title: 'error'.tr,
                                          snackPosition: SnackPosition.TOP,
                                          message: 'errorUpdatingStatus'.tr,
                                          persistant: false,
                                          bgColor: Colors.red);
                                    }
                                    meetingsController.refreshMeetingsPage();
                                    Navigator.of(context).pop();
                                  });
                                },
                                text: 'accept'.tr)
                            : LoadingAnimationWidget.flickr(
                                leftDotColor: AppColors.kRoyalBlue,
                                rightDotColor: AppColors.kBlue,
                                size: 30),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _proposeNewTime(widget.meeting);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 11.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.0),
                            ),
                            side: const BorderSide(color: Colors.blue),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(
                                Get.find<DashboardController>()
                                        .isEnglishSelected
                                        .value
                                    ? 0
                                    : 8.0),
                            child: Text(
                              'proposeNewTime'.tr,
                              style: const TextStyle(color: Colors.blue),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextButton.icon(
                          style:
                              TextButton.styleFrom(foregroundColor: Colors.red),
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () async {
                            if (widget.isAlreadyAccepted) {
                              Snack.show(
                                  title: 'notAvailable'.tr,
                                  message: 'alreadyApproved'.tr,
                                  snackPosition: SnackPosition.TOP,
                                  persistant: false,
                                  duration: const Duration(seconds: 5),
                                  icon: Icons.warning);
                              return;
                            }

                            MeetingsRepo()
                                .updateAppointmentStatus(widget.meeting, 3)
                                .then((value) async {
                              if (value) {
                                await Get.closeCurrentSnackbar();
                                Snack.show(
                                    title: 'success'.tr,
                                    message: 'meetingRejected'.tr,
                                    snackPosition: SnackPosition.TOP,
                                    persistant: false,
                                    bgColor: Colors.green);

                                widget.onSuccess();
                              } else {
                                await Get.closeCurrentSnackbar();
                                Snack.show(
                                    title: 'error'.tr,
                                    snackPosition: SnackPosition.TOP,
                                    message: 'errorUpdatingStatus'.tr,
                                    persistant: false,
                                    bgColor: Colors.red);
                              }
                              meetingsController.refreshMeetingsPage();

                              Navigator.of(context).pop();
                            });
                          },
                          label: Text(
                            'rejectMeeting'.tr,
                            style: const TextStyle(
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w700,
                                color: Colors.red),
                          )),
                    ),
                  )
                ],
              ),

            if (widget.meeting.status != 'Pending' &&
                widget.meeting.status != 'NewTimeProposed')
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                  child: Text(
                    widget.meeting.status!.tr,
                    style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.kBlue),
                  ),
                ),
              ),
            if (widget.meeting.status != 'Pending' &&
                widget.meeting.status == 'NewTimeProposed')
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                  child: Text(
                    'New Time Proposed',
                    style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.kBlue),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
