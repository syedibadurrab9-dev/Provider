import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:jothidam/app/features/calling/presentation/controllers/call_events_controller.dart';
import 'package:jothidam/app/features/calling/presentation/screens/feedback_screen.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/call_duration.dart';
import 'package:jothidam/app/core/widgets/dialog_popup.dart';

import 'package:jothidam/app/features/calling/presentation/widgets/going_to_dashboard_dialog.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/ongoing_call_message_popup.dart';
import 'package:jothidam/app/features/calling/presentation/widgets/video_call_button.dart';
import 'package:jothidam/app/core/controllers/storage_controller.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/core/widgets/customAppBarBg.dart';
import 'package:jothidam/app/features/doc_upload/widgets/upload_files_popup.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

const String appId = "0831d09258324b609a31442c952dfda7";

// ignore: must_be_immutable
class OngoingVideoCallScreen extends StatefulWidget {
  final String callId;
  String consumerName;
  String consumerImage;
  OngoingVideoCallScreen(
      {super.key,
      required this.consumerName,
      required this.callId,
      required this.consumerImage});

  @override
  _OngoingVideoCallScreenState createState() => _OngoingVideoCallScreenState();
}

class _OngoingVideoCallScreenState extends State<OngoingVideoCallScreen> {
  final _users = <int>[];
  final _infoStrings = <String>[];
  bool muted = false;
  RtcEngine? _engine;
  bool videoDisabled = false;
  bool isRemoteVideoOn = true;
  TimeOfDay? startDuration;
  TimeOfDay? endDuration;

  bool isCallConnected = false;

  @override
  void initState() {
    super.initState();
    initialize();
  }

  @override
  void dispose() {
    _users.clear();
    _engine!.leaveChannel();
    _engine!.release();
    super.dispose();
  }

  Future<void> initialize() async {
    final Map<String, dynamic> m = StorageController().getStoredPayload();

    await [Permission.camera, Permission.microphone].request();

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(appId: appId));

    await _engine!
        .setChannelProfile(ChannelProfileType.channelProfileLiveBroadcasting);
    await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

    await _engine!.enableVideo();

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onLocalVideoStateChanged: (source, state, reason) {
          if (state == LocalVideoStreamState.localVideoStreamStateStopped) {
            videoDisabled = true;
            setState(() {});
          }
          if (state == LocalVideoStreamState.localVideoStreamStateCapturing) {
            videoDisabled = false;
            setState(() {});
          }
        },
        onRemoteVideoStateChanged:
            (connection, remoteUid, state, reason, elapsed) {
          if (state == RemoteVideoState.remoteVideoStateStopped) {
            isRemoteVideoOn = false;
            setState(() {});
          }
          if (state == RemoteVideoState.remoteVideoStateStarting) {
            isRemoteVideoOn = true;
            setState(() {});
          }
        },
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          setState(() {
            _infoStrings.add('Joined channel: ${connection.channelId}');
            isCallConnected = true;
            startDuration = TimeOfDay.now();
          });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          CallEventsController.submitCallLog(
              'CallConnected', 'Call connected successfully', widget.callId);
          setState(() {
            _users.add(remoteUid);
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          setState(() {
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
            _users.remove(remoteUid);
            _onCallEnd();
          });
        },
        onError: (ErrorCodeType err, String msg) {
          setState(() {
            _infoStrings.add('Error: $err - $msg');
          });
        },
      ),
    );
    WakelockPlus.enable();

    await _engine!
        .joinChannel(
      token: m['data']['AccessToken'],
      channelId: m['data']['ChannelName'],
      uid: 0,
      options: const ChannelMediaOptions(),
    )
        .then((v) {
      setState(() {
        isCallConnected = true;
        CallEventsController.submitCallLog(
            'CallConnected', 'Call connected successfully', widget.callId);
      });
    });
  }

  Widget _toolbar() {
    return Container(
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              Get.dialog(UploadFilesPopup(
                callId: widget.callId,
              ));
            },
            child: VideoCallButton(
              imageName: 'share-file',
              isDisabled: false,
            ),
          ),
          GestureDetector(
              onTap: () async {
                if (videoDisabled) {
                  videoDisabled = false;
                  _engine!.enableLocalVideo(!videoDisabled);
                  setState(() {});
                } else {
                  videoDisabled = true;
                  _engine!.enableLocalVideo(!videoDisabled);
                  setState(() {});
                }
              },
              child: VideoCallButton(
                imageName: 'Video',
                isDisabled: videoDisabled,
              )),
          GestureDetector(
              onTap: () {
                _onToggleMute();
              },
              child: VideoCallButton(
                imageName: 'Voice',
                isDisabled: muted,
              )),
          GestureDetector(
              onTap: () {
                Get.dialog(DialogPopup(
                  onConfirm: _onCallEnd,
                  text: 'Are you sure you want to end the call?',
                ));
              },
              child: VideoCallButton(imageName: 'Call'))
        ],
      ),
    );
  }

  Widget _viewRows() {
    final views = _users.map((uid) => _videoView(uid)).toList();
    views.add(_videoView(0));

    return Column(
      children: List.generate(
        views.length,
        (index) {
          // Remote user's video view
          if (index < _users.length) {
            return Expanded(
              child:
                  !isRemoteVideoOn ? _buildVideoDisabledWidget() : views[index],
            );
          }
          // Local user's video view
          else {
            return Expanded(
              child: videoDisabled ? _buildVideoDisabledWidget() : views[index],
            );
          }
        },
      ),
    );
  }

  Widget _videoView(int uid) {
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: _engine!,
        canvas: VideoCanvas(
          uid: uid,
        ),
      ),
    );
  }

  void _onCallEnd() {
    WakelockPlus.disable();
    endDuration = TimeOfDay.now();
    CallEventsController.submitCallLog(
        'CallEnded', 'Call Disconnected successfully', widget.callId);
    _engine!.release();

    // Get.dialog(const GoingToDashboardDialog());
    if (startDuration != null) {
      Get.to(() => FeedBackScreen(
            callId: widget.callId,
            name: widget.consumerName,
            imgUrl: widget.consumerImage,
            startDuration: startDuration ?? TimeOfDay.now(),
            endDuration: endDuration ?? TimeOfDay.now(),
            dateTime: DateTime.now(),
          ));
    } else {
      Get.dialog(const GoingToDashboardDialog());
    }
  }

  void _onToggleMute() {
    CallEventsController.submitCallLog(
        'Status', 'Astrologer muted the mic', widget.callId);
    setState(() {
      muted = !muted;
      _engine!.muteLocalAudioStream(muted);
    });
  }

  void _onSwitchCamera() {
    CallEventsController.submitCallLog(
        'Status', 'Astrologer switched the camera', widget.callId);
    _engine!.switchCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: !isCallConnected
          ? PreferredSize(
              preferredSize: const Size(double.infinity, 100),
              child: CustomHeader(
                title: 'Connecting...',
                onBackPressed: () {
                  Get.back();
                },
              ),
            )
          : null,
      body: Center(
        child: isCallConnected
            ? Stack(
                children: [
                  _viewRows(),
                  _toolbar(),
                  const Positioned(
                      top: 40, left: 15, child: CallDuration(startTimer: true)),
                  // Positioned(
                  //   bottom: MediaQuery.of(context).size.height * 0.5,
                  //   right: 15,
                  //   child: OngoingCallMessagePopup(
                  //     text: 'No message',
                  //   ),
                  // ),
                ],
              )
            : LoadingAnimationWidget.flickr(
                leftDotColor: AppColors.kRoyalBlue,
                rightDotColor: AppColors.kBlue,
                size: 40),
      ),
    );
  }
}

Widget _buildVideoDisabledWidget() {
  return Container(
    color: Colors.white,
    child: Center(
        child: Padding(
      padding: const EdgeInsets.all(100),
      child: Image.asset('assets/icons/video_disabled.png'),
    )),
  );
}
