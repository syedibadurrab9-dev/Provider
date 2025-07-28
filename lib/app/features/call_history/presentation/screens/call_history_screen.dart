import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/colorconstant.dart';

import 'package:jothidam/app/features/call_history/presentation/controllers/call_history_controller.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/call_history/presentation/screens/feedback_screen.dart';
import 'package:jothidam/app/features/call_history/presentation/screens/view_call_doc_screen.dart';
import 'package:jothidam/app/features/meetings/domain/converter/int_to_month_coverter.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';

class CallHistoryScreen extends StatelessWidget {
  final controller = Get.find<CallHistoryController>();

  CallHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    controller.fetchHistory();
    return Scaffold(
        appBar: PreferredSize(
          preferredSize:
              Size(double.infinity, MediaQuery.of(context).size.height * 0.18),
          child: Column(
            children: [
              CustomHeader(
                title: 'callHistory'.tr,
                onBackPressed: () {
                  Get.back();
                },
              ),
              Container(
                margin: const EdgeInsets.only(left: 15),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    SizedBox(
                      width: 250,
                      child: TextField(
                        autocorrect: true,
                        controller: controller.textController,
                        decoration: InputDecoration(
                            focusedBorder: InputBorder.none,
                            labelText: 'search'.tr,
                            prefixIcon: Image.asset(
                                scale: 3,
                                'assets/call_history_buttons/Search.png')),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: const EdgeInsets.only(top: 13, right: 15),
                      height: 45,
                      width: 45,
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            Color.fromRGBO(51, 51, 153, 1),
                            Color.fromRGBO(0, 240, 255, 1),
                          ]),
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Image.asset(
                            'assets/call_history_buttons/Filter.png'),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            controller.isLoaded.value = false;
            controller.fetchHistory();
          },
          child: Obx(
            () => controller.showLoading.value
                ? Center(
                    child: LoadingAnimationWidget.flickr(
                        leftDotColor: AppColors.kRoyalBlue,
                        rightDotColor: AppColors.kBlue,
                        size: 40),
                  )
                : controller.filteredCalls.isNotEmpty
                    ? SizedBox(
                        height: double.infinity,
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: controller.filteredCalls.length,
                          itemBuilder: (context, index) {
                            final callDateTime = DateTime.parse(
                                controller.filteredCalls[index].callDateTime!);
                            return Container(
                              margin: const EdgeInsets.only(top: 8),
                              child: InkWell(
                                onTap: () async {
                                  if (controller
                                          .filteredCalls[index].feedback !=
                                      null) {
                                    log('${controller.filteredCalls[index].feedback!.toJson()}');
                                    Get.to(() => FeedBackScreen(
                                          callHistory:
                                              controller.filteredCalls[index],
                                          feedback: controller
                                              .filteredCalls[index].feedback!,
                                          name: controller.filteredCalls[index]
                                                      .consumerName!.length <=
                                                  20
                                              ? controller.filteredCalls[index]
                                                  .consumerName!
                                              : '${controller.filteredCalls[index].consumerName!.substring(0, 20)}...',
                                          imgUrl: controller
                                                  .filteredCalls[index]
                                                  .profilePictureUrl ??
                                              '',
                                          dateTime: DateTime.parse(controller
                                                  .filteredCalls[index]
                                                  .callDateTime ??
                                              DateTime.now().toString()),
                                          callDuration: controller
                                                  .filteredCalls[index]
                                                  .duration ??
                                              '00:00:00',
                                        ));
                                  } else {
                                    Get.closeAllSnackbars();

                                    Get.snackbar('No Feedback',
                                        'No feedback available for this call',
                                        snackPosition: SnackPosition.TOP,
                                        backgroundColor: AppColors.kBlue,
                                        colorText: Colors.white);
                                  }
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: ListTile(
                                    leading: controller.filteredCalls[index]
                                                .profilePictureUrl ==
                                            ''
                                        ? Image.asset(
                                            'assets/png/profilePlaceholder.png')
                                        : SizedBox(
                                            height: 50,
                                            width: 50,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(50 / 2),
                                              child: CachedNetworkImage(
                                                imageUrl: controller
                                                    .filteredCalls[index]
                                                    .profilePictureUrl!,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                    title: Row(
                                      children: [
                                        Text(
                                          '${controller.filteredCalls[index].consumerName!.split(' ')[0]}',
                                          style: const TextStyle(
                                              fontFamily: 'Montserrat',
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Image.asset(
                                                scale: 3,
                                                'assets/call_history_buttons/call_docs_icon.png'),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                if (controller
                                                    .filteredCalls[index]
                                                    .files
                                                    .isNotEmpty)
                                                  Get.to(() =>
                                                      ViewCallDocScreen(
                                                          docs: controller
                                                              .filteredCalls[
                                                                  index]
                                                              .files));
                                              },
                                              child: Text(
                                                '${controller.filteredCalls[index].files.length} ${'files'.tr}',
                                                style: const TextStyle(
                                                    fontFamily: 'Montserrat',
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 16,
                                                    color: Color.fromRGBO(
                                                        33, 155, 243, 1)),
                                              ),
                                            )
                                          ],
                                        )
                                      ],
                                    ),
                                    trailing: controller.filteredCalls[index]
                                                .callType! ==
                                            'video'
                                        ? Image.asset(
                                            'assets/call_history_buttons/Video.png',
                                            height: 25,
                                          )
                                        : Image.asset(
                                            'assets/call_history_buttons/Calling.png',
                                            height: 25,
                                          ),
                                    subtitle: Container(
                                      margin: const EdgeInsets.only(top: 10),
                                      child: Column(
                                        children: [
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                    scale: 3,
                                                    'assets/call_history_buttons/duration.png'),
                                                Flexible(
                                                  child: Text(
                                                    maxLines: 2,
                                                    controller
                                                                .filteredCalls[
                                                                    index]
                                                                .duration ==
                                                            ''
                                                        ? ' 00:00:00'
                                                        : ' ${controller.filteredCalls[index].duration} ● ${callDateTime.day} ${MonthConverter.monthNumberToName(callDateTime.month)} ${callDateTime.year}',
                                                    style: const TextStyle(
                                                        fontFamily:
                                                            'Montserrat',
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: Color.fromRGBO(
                                                            112, 112, 112, 1)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Lottie.network(
                              'https://lottie.host/6083e1ec-0165-4caa-be51-5a30fd886706/ue4O2IU9q2.json',
                              height: 250,
                            ),
                          ],
                        ),
                      ),
          ),
        ));
  }
}
