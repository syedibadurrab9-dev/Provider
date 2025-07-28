import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';

// ignore: must_be_immutable
class CustomMeetingStatus extends StatelessWidget {
  String status;
  CustomMeetingStatus({super.key, required this.status});

  final List<Color> containerColors = [
    //pending
    const Color.fromRGBO(244, 149, 12, 1),
    //confirmed
    const Color.fromRGBO(136, 192, 87, 1),
    //cancelled
    const Color.fromRGBO(255, 77, 77, 1),
    //new time purposed
    const Color.fromRGBO(73, 130, 252, 1),
    //expired
    const Color.fromRGBO(190, 190, 190, 1)
  ];

  Color buttonColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color.fromRGBO(244, 149, 12, 1);
      case 'accepted':
        return const Color.fromRGBO(136, 192, 87, 1);
      case 'rejected':
        return const Color.fromRGBO(255, 77, 77, 1);
      default:
        return const Color.fromRGBO(190, 190, 190, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 5, left: 5),
      decoration: BoxDecoration(
          color: buttonColor(), borderRadius: BorderRadius.circular(40)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
        child: Text(
          status,
          style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500,
              color: AppColors.kWhite,
              fontSize: 7.5),
        ),
      ),
    );
  }
}
