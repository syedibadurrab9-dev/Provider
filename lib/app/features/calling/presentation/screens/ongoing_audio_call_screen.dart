// audio_call_screen.dart

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/calling/presentation/controllers/call_events_controller.dart';
import 'package:jothidam/app/features/calling/presentation/screens/feedback_screen.dart';

import 'package:jothidam/app/features/calling/presentation/widgets/audio_call_button.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/call_duration.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/going_to_dashboard_dialog.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/ongoing_call_message_popup.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/features/doc_upload/widgets/upload_files_popup.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class OngoingAudioCallScreen extends StatefulWidget {
  final String channelName;
  final String token;
  final String appId;
  final String callerName;
  final String callerProfileUrl;
  final String providerProfileUrl;
  final String callId;

  const OngoingAudioCallScreen(
      {super.key,
      required this.channelName,
      required this.token,
      required this.providerProfileUrl,
      required this.appId,
      required this.callerName,
      required this.callId,
      required this.callerProfileUrl});

  @override
  State<OngoingAudioCallScreen> createState() => _OngoingAudioCallScreenState();
}

class _OngoingAudioCallScreenState extends State<OngoingAudioCallScreen> {
  RtcEngine? engine;
  bool isJoined = false;
  bool isMuted = false;
  bool isSpeakerOn = true;
  int? remoteUid;
  bool isCallConnected = false;
  bool startTimer = false;
  TimeOfDay? startDuration;
  TimeOfDay? endDuration;

  @override
  void initState() {
    super.initState();

    initializeAgora();
  }

  Future<void> initializeAgora() async {
    // Request microphone permission
    await [Permission.microphone].request();

    // Create RTC engine instance
    engine = createAgoraRtcEngine();
    await engine!.initialize(RtcEngineContext(
      appId: widget.appId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));

    // Register event handlers
    engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) {
        CallEventsController.submitCallLog('CallConnected',
            'Astrologer joined the channel for audio call', widget.callId);
        setState(() {
          isJoined = true;
        });
      },
      onUserJoined: (connection, uid, elapsed) {
        CallEventsController.submitCallLog('Status',
            'Consumer ${widget.callerName} joined the channel', widget.callId);
        setState(() {
          remoteUid = uid;
          isCallConnected = true;
          startTimer = true;
          startDuration = TimeOfDay.now();
        });
      },
      onUserOffline: (connection, uid, reason) {
        CallEventsController.submitCallLog(
            'Status',
            'Consumer ${widget.callerName} is currently offline',
            widget.callId);
        setState(() {
          remoteUid = null;
          endCall();
          showTopSnackBar(
            reverseCurve: Curves.ease,
            curve: Curves.ease,
            displayDuration: const Duration(seconds: 10),
            Overlay.of(context),
            const CustomSnackBar.error(
              backgroundColor: AppColors.kBlue,
              message: "Consumer has left the call",
            ),
          );
        });
      },
      onLeaveChannel: (connection, stats) {
        CallEventsController.submitCallLog(
            'Status',
            'Consumer ${widget.callerName} has left the channel',
            widget.callId);
        setState(() {
          isJoined = false;
          remoteUid = null;
        });
      },
    ));

    // Set audio profile and mode
    await engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await engine!.enableAudio();
    await engine!.setAudioProfile(
      profile: AudioProfileType.audioProfileDefault,
      scenario: AudioScenarioType.audioScenarioGameStreaming,
    );

    // Join the channel
    await engine!.joinChannel(
      token: widget.token,
      channelId: widget.channelName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  void toggleMute() {
    CallEventsController.submitCallLog(
        'Status', 'Astrologer has toggled the mute button', widget.callId);
    setState(() {
      isMuted = !isMuted;
      engine?.muteLocalAudioStream(isMuted);
    });
  }

  void toggleSpeaker() {
    CallEventsController.submitCallLog(
        'Status', 'Astrologer has toggled the speaker mode', widget.callId);
    setState(() {
      isSpeakerOn = !isSpeakerOn;
      engine?.setEnableSpeakerphone(isSpeakerOn);
    });
  }

  Future<void> endCall() async {
    CallEventsController.submitCallLog(
        'CallEnded', 'Call Disconnected successfully', widget.callId);
    const CallDuration(
      startTimer: false,
    );
    await engine?.leaveChannel();
    engine?.release();
    endDuration = TimeOfDay.now();
    // Get.dialog(const GoingToDashboardDialog()); //TODO uncomment after feedback

    if (startDuration != null) {
      Get.to(() => FeedBackScreen(
            callId: widget.callId,
            name: widget.callerName,
            imgUrl: widget.callerProfileUrl,
            startDuration: startDuration ?? TimeOfDay.now(),
            endDuration: endDuration ?? TimeOfDay.now(),
            dateTime: DateTime.now(),
          ));
    } else {
      Get.dialog(const GoingToDashboardDialog());
    }
  }

  @override
  void dispose() {
    engine!.leaveChannel();
    engine!.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isCallConnected ? Colors.black : Colors.white,
      appBar: !isCallConnected
          ? PreferredSize(
              preferredSize: const Size(double.infinity, 100),
              child: CustomHeader(
                title: 'Connecting...',
                onBackPressed: () async {
                  Get.back();

                  await engine?.leaveChannel();
                  await engine?.release();
                },
              ),
            )
          : null,
      body: SafeArea(
          child: Center(
              child: isCallConnected
                  ? Container(
                      margin: const EdgeInsets.only(
                          bottom: 22, left: 18, right: 18),
                      decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 53, 53, 53),
                          borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            //top items
                            children: [
                              Center(
                                child: Container(
                                    width: 140,
                                    height: 140,
                                    margin: const EdgeInsets.only(top: 70),
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(100),
                                        gradient: const LinearGradient(colors: [
                                          Color.fromARGB(255, 51, 51, 153),
                                          Color.fromARGB(255, 0, 240, 255),
                                        ])),
                                    child: ClipOval(
                                      child: widget.callerProfileUrl != ''
                                          ? Image.network(
                                              widget.callerProfileUrl,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              'assets/png/profilePlaceholder.png',
                                              fit: BoxFit.cover,
                                            ),
                                    )),
                              ),
                              Center(
                                child: Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    widget.callerName,
                                    style: const TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.kWhite,
                                        fontSize: 18),
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                    margin: const EdgeInsets.only(top: 15),
                                    child:
                                        CallDuration(startTimer: startTimer)),
                              ),
                              // Center(
                              //   child: Container(
                              //     margin: const EdgeInsets.only(top: 10),
                              //     child: OngoingCallMessagePopup(
                              //       text: 'No message',
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                          Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            child: Column(
                              //bottom items
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    margin: const EdgeInsets.only(
                                        right: 29, bottom: 40),
                                    width: 120,
                                    height: 160,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    child: widget.providerProfileUrl == ''
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Container(
                                              padding: const EdgeInsets.all(15),
                                              color: AppColors.kWhite,
                                              child: Center(
                                                child: Image.asset(
                                                  'assets/icons/video_disabled.png',
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          )
                                        : ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Image.network(
                                              widget.providerProfileUrl,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.85,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      AudioCallButton(
                                        imageName: 'Camera',
                                        isMuted: true,
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Get.dialog(UploadFilesPopup(
                                            callId: widget.callId,
                                          ));
                                        },
                                        child: AudioCallButton(
                                          imageName: 'share-file',
                                          isMuted: false,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          toggleMute();
                                        },
                                        child: AudioCallButton(
                                          imageName: 'Voice',
                                          isMuted: isMuted,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          Get.dialog(DialogPopup(
                                            onConfirm: endCall,
                                            text:
                                                'Are you sure you want to end the call?',
                                          ));
                                        },
                                        child: AudioCallButton(
                                          imageName: 'Call',
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    )
                  : Center(
                      child: LoadingAnimationWidget.flickr(
                          leftDotColor: AppColors.kRoyalBlue,
                          rightDotColor: AppColors.kBlue,
                          size: 40),
                    ))),
    );
  }
}
// // Example usage in another screen:
// void startCall() {
//   Navigator.push(
//     context,
//     MaterialPageRoute(
//       builder: (context) => OngoingAudioCallScreen(
//         channelName: 'your_channel_name',
//         token: 'your_agora_token',
//         appId: 'your_agora_app_id',
//       ),
//     ),
//   );
// }
