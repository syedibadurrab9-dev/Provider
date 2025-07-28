import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/core/widgets/customButtonGradient.dart';
import 'package:jothidam/app/features/call_history/data/model/call_history.dart';
import 'package:jothidam/app/features/call_history/data/model/feedback.dart';
import 'package:jothidam/app/features/calling/presentation/controllers/call_events_controller.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/going_to_dashboard_dialog.dart';

class FeedBackScreen extends StatelessWidget {
  final String callId;
  final String name;
  final String imgUrl;
  final TimeOfDay startDuration;
  final TimeOfDay endDuration;
  final DateTime dateTime;

  const FeedBackScreen({
    super.key,
    required this.name,
    required this.callId,
    required this.imgUrl,
    required this.startDuration,
    required this.endDuration,
    required this.dateTime,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CallEventsController());
    CallFeedback feedback = CallFeedback(
        communicationLevel: 0,
        callId: callId,
        description: '',
        qualityOfService: 0,
        valueOfService: 0);
    log('$name , $imgUrl , $startDuration , $endDuration , $dateTime , ');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await Get.dialog(const GoingToDashboardDialog());
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(242, 255, 255, 255),
        appBar: PreferredSize(
            preferredSize: const Size(double.infinity, 150),
            child: CustomHeader(
              title: 'Give Feedback',
              onBackPressed: () async {
                await Get.dialog(const GoingToDashboardDialog());
              },
            )),
        body: SingleChildScrollView(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
                color: AppColors.kWhite,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          height: 80,
                          width: 80,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(80 / 2),
                            child: CachedNetworkImage(
                              imageUrl: imgUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const CircleAvatar(
                                backgroundColor: Colors.transparent,
                                radius: 25,
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  CircleAvatar(
                                radius: 25,
                                backgroundImage: AssetImage(
                                    'assets/images/profilePlaceholder.png'),
                              ),
                              imageBuilder: (context, imageProvider) =>
                                  CircleAvatar(
                                backgroundImage: imageProvider,
                                radius: 25,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 12,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Montserrat',
                                  fontSize: 16),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              textAlign: TextAlign.start,
                              // '24 May 2024 ● 02:00 - 04:30',
                              '${dateTime.day} ${DatetimeFormatter.getMonthName(dateTime.month)} ${dateTime.year} ● ${DatetimeFormatter.convertHourToAmPm(startDuration.hour)}:${startDuration.minute} - ${DatetimeFormatter.convertHourToAmPm(endDuration.hour)}:${endDuration.minute} ${DatetimeFormatter.checkAmPm(endDuration.hour)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Montserrat',
                                  fontSize: 14),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Image.asset(
                                    scale: 3.5,
                                    'assets/call_history_buttons/duration.png'),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  textAlign: TextAlign.start,
                                  '${((endDuration.hour * 60 + endDuration.minute) - (startDuration.hour * 60 + startDuration.minute) + 1)} Mins',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Montserrat',
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Divider(
                        color: Colors.grey,
                      ),
                    ),
                    // Text(
                    //   textAlign: TextAlign.start,
                    //   'Total amount charged CAD $deductedCharges',
                    //   style: const TextStyle(
                    //       fontFamily: 'Montserrat',
                    //       fontWeight: FontWeight.bold,
                    //       fontSize: 15,
                    //       color: Color.fromRGBO(51, 51, 153, 1)),
                    // )
                  ],
                )),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('How was the service?',
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black)),
            ),
            Container(
              color: AppColors.kWhite,
              width: double.infinity,
              margin: const EdgeInsets.only(left: 10, right: 10),
              padding: const EdgeInsets.only(
                  left: 15, right: 15, top: 10, bottom: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 5, bottom: 5),
                    child: Text('Communication level',
                        style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Color.fromRGBO(112, 112, 112, 1))),
                  ),
                  RatingBar.builder(
                    unratedColor: const Color.fromRGBO(233, 235, 239, 1),
                    itemSize: 27,
                    initialRating: 0,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 3.0),
                    itemBuilder: (context, _) => const Icon(
                      Icons.star,
                      color: Color.fromRGBO(248, 206, 27, 1),
                    ),
                    onRatingUpdate: (rating) {
                      print(rating);
                      feedback.communicationLevel =
                          int.parse(rating.toInt().toString());
                    },
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 5, bottom: 5),
                    child: Text('Quality of service',
                        style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Color.fromRGBO(112, 112, 112, 1))),
                  ),
                  RatingBar.builder(
                    unratedColor: const Color.fromRGBO(233, 235, 239, 1),
                    itemSize: 27,
                    initialRating: 0,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 3.0),
                    itemBuilder: (context, _) => const Icon(
                      Icons.star,
                      color: Color.fromRGBO(248, 206, 27, 1),
                    ),
                    onRatingUpdate: (rating) {
                      print(rating);
                      feedback.qualityOfService =
                          int.parse(rating.toInt().toString());
                    },
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 5, bottom: 5),
                    child: Text('Value of service',
                        style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Color.fromRGBO(112, 112, 112, 1))),
                  ),
                  RatingBar.builder(
                    unratedColor: const Color.fromRGBO(233, 235, 239, 1),
                    itemSize: 27,
                    initialRating: 0,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 3.0),
                    itemBuilder: (context, _) => const Icon(
                      Icons.star,
                      color: Color.fromRGBO(248, 206, 27, 1),
                    ),
                    onRatingUpdate: (rating) {
                      print(rating);
                      feedback.valueOfService =
                          int.parse(rating.toInt().toString());
                    },
                  )
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Text('Describe ',
                      style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.black)),
                  Text('(Optional)',
                      style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                          color: Color.fromRGBO(112, 112, 112, 1))),
                ],
              ),
            ),
            Container(
              color: AppColors.kWhite,
              width: double.infinity,
              margin: const EdgeInsets.only(left: 10, right: 10),
              padding: const EdgeInsets.only(
                  left: 15, right: 15, top: 10, bottom: 10),
              child: TextField(
                controller: controller.callFeedbackDescriptionController,
                maxLines: 6,
                decoration: const InputDecoration(border: InputBorder.none),
              ),
            ),
          ],
        )),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          height: 50,
          child: Obx(
            () => CustomButtonGradient(
                isLoader: controller.sendingFeedback.value,
                onTap: () async {
                  feedback.description =
                      controller.callFeedbackDescriptionController.text;

                  log('Feedback : ${feedback.toJson()}');
                  controller.sendingFeedback.value = true;

                  await controller.sendFeedback(feedback.toJson());
                },
                text: 'Submit'),
          ),
        ),
      ),
    );
  }
}
