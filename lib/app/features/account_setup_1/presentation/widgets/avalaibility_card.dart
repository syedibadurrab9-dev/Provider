import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/widgets/snack.dart';
import 'package:jothidam/app/features/manage_avalibility/data/model/availability.dart';

import '../../../../colorconstant.dart';
import '../../../../dimensions.dart';
import '../../../../fontsizes.dart';

class AvailabilityDayCard extends StatelessWidget {
  final Availability availability;
  final dynamic controller;

  const AvailabilityDayCard(
      {super.key, required this.availability, this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.kWhite,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () async {
                  bool wasAvailable = availability.isAvailable;

                  if (!wasAvailable) {
                    TimeOfDay? startTime = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 9, minute: 0),
                    );

                    if (startTime != null) {
                      log(startTime.hour.toString());
                      TimeOfDay? endTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                            hour: startTime.hour + 1, minute: startTime.minute),
                      );
                      if (endTime != null) {
                        if (controller.isTimeSlotValid(
                            availability.dayOfWeek, startTime, endTime)) {
                          controller.addTimeSlot(
                              availability.dayOfWeek, startTime, endTime);
                          controller
                              .toggleDayAvailability(availability.dayOfWeek);
                        } else {
                          Snack.show(
                              title: 'Error',
                              message:
                                  'The selected time slot overlaps with an existing one or is invalid.',
                              persistant: false,
                              bgColor: Colors.red,
                              icon: Icons.error,
                              snackPosition: SnackPosition.TOP);

                          // Uncheck if invalid time slot
                        }
                      } else {
                        // controller.toggleDayAvailability(availability
                        //     .dayOfWeek); // Uncheck if no time slot added
                      }
                    } else {
                      // controller.toggleDayAvailability(availability
                      //     .dayOfWeek); // Uncheck if no time slot added
                    }
                  }
                },
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: availability.isAvailable
                          ? AppColors.kAppGradient
                          : [Colors.white, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: availability.isAvailable
                          ? Colors.transparent
                          : Colors.grey,
                    ),
                  ),
                  child: availability.isAvailable
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 15,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Text(availability.dayOfWeek, style: FontSize.txt14_600),
            ],
          ),
          const SizedBox(width: 15),
          if (availability.isAvailable)
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(availability.timeSlots.length, (index) {
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(
                                      Dimensions.PADDING_SIZE_8),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: AppColors.kGrey)),
                                  child: Text(
                                    availability.timeSlots[index]
                                        .formatTimeOfDay(
                                            availability
                                                .timeSlots[index].startHour,
                                            availability
                                                .timeSlots[index].startMinute),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                const Text(' - '),
                                Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(
                                      Dimensions.PADDING_SIZE_8),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: AppColors.kGrey)),
                                  child: Text(
                                    availability.timeSlots[index]
                                        .formatTimeOfDay(
                                            availability
                                                .timeSlots[index].endHour,
                                            availability
                                                .timeSlots[index].endMinute),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Dimensions.PADDING_SIZE_10.spaceX,
                          InkWell(
                              onTap: () {
                                controller.removeTimeSlot(
                                    availability.dayOfWeek, index);
                              },
                              child: const Icon(
                                Icons.close,
                                color: AppColors.kGrey,
                              )),
                        ],
                      ),
                      Dimensions.PADDING_SIZE_10.spaceY,
                    ],
                  );
                }),
              ),
            ),
          const SizedBox(width: 15),
          if (availability.isAvailable)
            GestureDetector(
              onTap: () async {
                TimeOfDay? startTime = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 0),
                );
                if (startTime != null) {
                  TimeOfDay? endTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                        hour: startTime.hour + 1, minute: startTime.minute),
                  );
                  if (endTime != null) {
                    if (controller.isTimeSlotValid(
                        availability.dayOfWeek, startTime, endTime)) {
                      controller.addTimeSlot(
                          availability.dayOfWeek, startTime, endTime);
                    } else {
                      Get.snackbar(
                          'Error', 'Time slot overlaps with existing one',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red,
                          colorText: Colors.white);
                    }
                  }
                }
              },
              child: Container(
                height: 20,
                width: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.kAppGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
          if (!availability.isAvailable)
            const Align(
              alignment: Alignment.centerRight,
              child: Text('Unavailable', style: TextStyle(color: Colors.grey)),
            ),
        ],
      ),
    );
  }
}
