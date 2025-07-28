import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/helpers/dateTime_formatter.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/call_history/data/model/call_history.dart';
import 'package:jothidam/app/features/call_history/data/model/feedback.dart';
import 'package:jothidam/app/features/call_history/presentation/screens/doc_screen.dart';

class FeedBackScreen extends StatelessWidget {
  final String name;
  final String imgUrl;
  final String callDuration;

  final DateTime dateTime;
  final CallFeedback feedback;
  final CallHistory callHistory;

  const FeedBackScreen(
      {super.key,
      required this.name,
      required this.imgUrl,
      required this.callDuration,
      required this.callHistory,
      required this.dateTime,
      required this.feedback});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(248, 255, 255, 255),
      appBar: PreferredSize(
          preferredSize: const Size(double.infinity, 150),
          child: CustomHeader(
            title: 'Call Feedback',
            onBackPressed: () {
              Get.back();
            },
          )),
      body: SingleChildScrollView(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              width: double.maxFinite,
              margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
              padding: const EdgeInsets.only(
                  left: 15, right: 15, top: 10, bottom: 10),
              color: AppColors.kWhite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      SizedBox(
                        height: 70,
                        width: 70,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(80 / 2),
                          child: imgUrl != ''
                              ? CachedNetworkImage(
                                  imageUrl: imgUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      const CircleAvatar(
                                    backgroundColor: Colors.transparent,
                                    radius: 25,
                                    child: CircularProgressIndicator(),
                                  ),
                                  imageBuilder: (context, imageProvider) =>
                                      CircleAvatar(
                                    backgroundImage: imageProvider,
                                    radius: 25,
                                  ),
                                )
                              : Image.asset(
                                  'assets/png/profilePlaceholder.png'),
                        ),
                      ),
                      const SizedBox(
                        width: 12,
                      ),
                      Container(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    textAlign: TextAlign.start,
                                    name.length > 15
                                        ? '${name.substring(0, 15)}...'
                                        : name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Montserrat',
                                        fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('CAD 359.6',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.kRoyalBlue,
                                        fontFamily: 'Montserrat',
                                        fontSize: 14)),
                              ],
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            Row(
                              children: [
                                Image.asset(
                                    scale: 3.5,
                                    'assets/call_history_buttons/Calendar.png'),
                                Text(
                                  textAlign: TextAlign.start,
                                  // '24 May 2024 ● 02:00 - 04:30',
                                  ' ${dateTime.day} ${DatetimeFormatter.getMonthName(dateTime.month)} ${dateTime.year}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color.fromRGBO(112, 112, 112, 1),
                                      fontFamily: 'Montserrat',
                                      fontSize: 12),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Image.asset(
                                    scale: 3.5,
                                    'assets/call_history_buttons/duration.png'),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  textAlign: TextAlign.start,
                                  '$callDuration',
                                  style: const TextStyle(
                                      color: Color.fromRGBO(112, 112, 112, 1),
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Montserrat',
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  // const Padding(
                  //   padding: EdgeInsets.all(8.0),
                  //   child: Divider(
                  //     color: Colors.grey,
                  //   ),
                  // ),
                  // Text(
                  //   textAlign: TextAlign.start,
                  //   'Total amount charged CAD $deductedCharges',
                  //   style: TextStyle(
                  //       fontFamily: 'Montserrat',
                  //       fontWeight: FontWeight.bold,
                  //       fontSize: 15,
                  //       color: Color.fromRGBO(51, 51, 153, 1)),
                  // )
                ],
              )),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Text('Client Review',
                    style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.black)),
              ],
            ),
          ),
          Container(
            color: AppColors.kWhite,
            width: double.infinity,
            margin: const EdgeInsets.only(left: 10, right: 10),
            padding:
                const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
            child: Text(
                feedback.description != ''
                    ? feedback.description!
                    : 'No Description!',
                style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.grey)),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Review Breakdown',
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
            padding:
                const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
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
                SizedBox(
                  height: 30,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          Icons.star,
                          color: index < feedback.communicationLevel!
                              ? const Color.fromRGBO(248, 206, 27, 1)
                              : const Color.fromRGBO(233, 235, 239, 1),
                        ),
                      );
                    },
                    itemCount: 5,
                  ),
                ),

                // RatingBar.builder(
                //   unratedColor: Color.fromRGBO(233, 235, 239, 1),
                //   itemSize: 27,
                //   initialRating: 0,
                //   minRating: 1,
                //   direction: Axis.horizontal,
                //   allowHalfRating: false,
                //   itemCount: 5,
                //   itemPadding: EdgeInsets.symmetric(horizontal: 3.0),
                //   itemBuilder: (context, _) => Icon(
                //     Icons.star,
                //     color: Color.fromRGBO(248, 206, 27, 1),
                //   ),
                //   onRatingUpdate: (rating) {
                //     print(rating);
                //   },
                // ),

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
                SizedBox(
                  height: 30,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          Icons.star,
                          color: index < feedback.qualityOfService!
                              ? const Color.fromRGBO(248, 206, 27, 1)
                              : const Color.fromRGBO(233, 235, 239, 1),
                        ),
                      );
                    },
                    itemCount: 5,
                  ),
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
                SizedBox(
                  height: 30,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          Icons.star,
                          color: index < feedback.valueOfService!
                              ? const Color.fromRGBO(248, 206, 27, 1)
                              : const Color.fromRGBO(233, 235, 239, 1),
                        ),
                      );
                    },
                    itemCount: 5,
                  ),
                ),
              ],
            ),
          ),
          if (callHistory.files.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Text('Client Documents',
                      style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.black)),
                ],
              ),
            ),
          if (callHistory.files.isNotEmpty)
            Container(
                color: AppColors.kWhite,
                width: double.infinity,
                margin: const EdgeInsets.only(left: 10, right: 10),
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
                child: Column(
                  children: [
                    ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: callHistory.files
                            .where((item) => item.isProvider == false)
                            .length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 55,
                                  height: 55,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: CachedNetworkImage(
                                      imageUrl:
                                          !callHistory.files[index].isProvider
                                              ? callHistory.files[index].url
                                              : '',
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          const CircleAvatar(
                                        backgroundColor: Colors.transparent,
                                        radius: 25,
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 15,
                                ),
                                Text('Document ${index + 1}',
                                    style: const TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    )),
                                Spacer(),
                                InkWell(
                                  onTap: () {
                                    Get.to(() => DocScreen(
                                        url: callHistory.files[index].url));
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.photo,
                                          size: 17,
                                          color: AppColors.kRoyalBlue),
                                      SizedBox(
                                        width: 3,
                                      ),
                                      Text(
                                        'View',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: AppColors.kRoyalBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          );
                        }),
                  ],
                )),
        ],
      )),
    );
  }
}
