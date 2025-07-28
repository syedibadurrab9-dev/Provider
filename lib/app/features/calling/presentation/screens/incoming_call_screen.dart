import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/core/controllers/ringtone_controller.dart';

import 'package:jothidam/app/features/calling/presentation/screens/ongoing_audio_call_screen.dart';

import 'package:jothidam/app/features/calling/presentation/screens/ongoing_video_call_screen.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/ongoing_call_message_popup.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/user_model.dart';
import 'package:jothidam/app/features/app_intro/presentation/screens/splash_screen.dart';

const String appId = "0831d09258324b609a31442c952dfda7";

// ignore: must_be_immutable
class IncomingCallScreen extends StatefulWidget {
  Map<String, dynamic>? storedPayload;

  IncomingCallScreen({super.key});

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen> {
  List<Color> btn_container_gradient() {
    if (y_position > 0) {
      return [Colors.red, const Color.fromRGBO(199, 52, 52, 0)];
    }
    if (y_position < 0) {
      return [Colors.green, const Color.fromRGBO(52, 199, 89, 0)];
    } else {
      return [
        const Color.fromRGBO(52, 199, 89, 0.5),
        const Color.fromRGBO(52, 199, 89, 0),
      ];
    }
  }

  double y_position = 0.0;
  String callerName = '';
  String callerImageUrl = '';
  @override
  void initState() {
    widget.storedPayload = StorageController().getStoredPayload();

    callerName = widget.storedPayload!['data']['ConsumerName'];
    if (widget.storedPayload!['data']['ConsumerProfilePictureUrl'] != '' &&
        widget.storedPayload!['data']['ConsumerProfilePictureUrl'] != null) {
      callerImageUrl =
          widget.storedPayload!['data']['ConsumerProfilePictureUrl'];
    } else {
      callerImageUrl = '';
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
              child: Container(
            height: 124,
            width: 124,
            margin: const EdgeInsets.only(top: 147),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: callerImageUrl != ''
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Image.network(fit: BoxFit.cover, callerImageUrl),
                  )
                : Image.asset(
                    'assets/png/profilePlaceholder.png',
                    fit: BoxFit.cover,
                  ),
          )),
          Container(
            margin: const EdgeInsets.only(top: 10),
            child: Center(
              child: Text(
                callerName,
                style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'Montserrat-SemiBold',
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 10),
            child: Center(
              child: OngoingCallMessagePopup(
                height: 37,
                width: 103,
                iconPath: 'assets/icons/Message.png',
                text: 'Reply',
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 138),
              child: const Text(
                'Swipe up to answer',
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Montserrat',
                    color: Color.fromRGBO(112, 112, 112, 1)),
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 30),
              width: 102,
              height: 192,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: btn_container_gradient()),
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(60),
                      topRight: Radius.circular(60))),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: y_position,
                    child: GestureDetector(
                      onPanEnd: (details) {
                        if (y_position <= -90) {
                          y_position = 0;
                          RingtoneController.stopRinging();

                          UserModel savedUserInfo =
                              StorageController().getUserInfo() ?? UserModel();

                          String providerImageUrl =
                              savedUserInfo.profilePictureUrl ?? '';

                          // if (context.canPop()) {
                          //   if (mounted) setState(() {}); //TODO: Caution

                          //   context.pop();
                          // }

                          if (widget.storedPayload!['data']['CallType'] ==
                                  'video' &&
                              widget.storedPayload!['data']['CallType'] !=
                                  null) {
                            Get.off(() => OngoingVideoCallScreen(
                                  consumerImage: callerImageUrl,
                                  consumerName: widget.storedPayload!['data']
                                      ['ConsumerName'],
                                  callId: widget.storedPayload!['data']
                                      ['CallId'],
                                ));
                          } else if (widget.storedPayload!['data']
                                      ['CallType'] ==
                                  'audio' &&
                              widget.storedPayload!['data']['CallType'] !=
                                  null) {
                            Get.off(
                              () => OngoingAudioCallScreen(
                                  callId: widget.storedPayload!['data']
                                      ['CallId'],
                                  providerProfileUrl: providerImageUrl,
                                  callerName: widget.storedPayload!['data']
                                          ['ConsumerName'] ??
                                      'Consumer',
                                  callerProfileUrl:
                                      widget.storedPayload!['data']
                                              ['ConsumerProfilePictureUrl'] ??
                                          '',
                                  channelName: widget.storedPayload!['data']
                                      ['ChannelName'],
                                  token: widget.storedPayload!['data']
                                      ['AccessToken'],
                                  appId: appId),
                            );
                          } else {
                            RingtoneController.stopRinging();
                            Get.offAll(() => const SplashScreen());
                          }
                        } else if (y_position >= 190) {
                          RingtoneController.stopRinging();
                          y_position = 0;
                          if (mounted) {
                            setState(() {});
                          }
                          Get.back();
                          // Get.offAll(() => DashboardScreen());

                          // if (context.canPop()) {
                          //   y_position = 0;
                          //   if (mounted) setState(() {});
                          //   context.pop();
                          // } else {
                          //   y_position = 0; //TODO: Caution
                          //   if (mounted) setState(() {});
                          //   context.push(RouteConstant.dashboard);
                          // }
                        } else {
                          RingtoneController.stopRinging();
                          y_position = 0;
                          if (mounted) setState(() {});
                        }
                      },
                      onPanUpdate: (details) {
                        setState(() {
                          y_position = y_position + details.delta.dy;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          height: 79.69,
                          width: 79.69,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                          child: Image.asset(
                              'assets/icons/incoming_call_slider.png'),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
