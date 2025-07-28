import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

const String appId = "6b2fcafc7d9c4d88bf81a05637ecb8e9";
const String initialToken =
    "007eJxTYLi3espu+WKzHU3S5yKWJfA+NmWffreibbJlKFtLDfOXYwsVGMySjNKSE9OSzVMsk01SLCyS0iwMEw1MzYzNU5OTLFIt2S5JpDcEMjJ07/vLzMgAgSA+C0NJanEJAwMAYC4gJA==";
const String channelName = "test"; // Replace with your actual channel name

class VideoController extends GetxController {
  late RtcEngine engine;
  int? remoteUid;
  bool isJoined = false;
  String currentToken = initialToken;
  bool isCameraOn = true;
  bool isMicOn = true;
  Duration callDuration = Duration.zero;
  late Timer _timer;

  @override
  void onInit() {
    super.onInit();
    startCallTimer();
    checkPermissionsAndInitializeAgora();
  }

  Future<void> checkPermissionsAndInitializeAgora() async {
    if (await Permission.camera.request().isGranted &&
        await Permission.microphone.request().isGranted) {
      print('Permissions granted');
      initAgora();
    } else {
      print('Permissions denied');
    }
  }

  Future<void> initAgora() async {
    engine = createAgoraRtcEngine();
    await engine.initialize(const RtcEngineContext(appId: appId));

    engine.registerEventHandler(RtcEngineEventHandler(
      onError: (ErrorCodeType code, String text) {
        print('Agora Error: $code text $text');
      },
      onUserJoined: (RtcConnection connection, int uid, int elapsed) {
        remoteUid = uid;
        update();
      },
      onUserOffline: (RtcConnection connection, int uid, UserOfflineReasonType reason) {
        remoteUid = null;
        update();
      },
    ));

    await engine.enableVideo();
    await engine.startPreview();
    await engine.joinChannel(
      token: currentToken,
      channelId: channelName,
      uid: 0,
      options: const ChannelMediaOptions(clientRoleType: ClientRoleType.clientRoleBroadcaster),
    );

    isJoined = true;
    update();
  }

  void startCallTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      callDuration = Duration(seconds: callDuration.inSeconds + 1);
      update();
    });
  }

  void stopCallTimer() {
    _timer.cancel();
  }

  void toggleCamera() {
    isCameraOn = !isCameraOn;
    engine.enableLocalVideo(isCameraOn);
    update();
  }

  void toggleMic() {
    isMicOn = !isMicOn;
    engine.muteLocalAudioStream(!isMicOn);
    update();
  }

  Future<void> switchCamera() async {
    await engine.switchCamera();
    update();
  }

  Future<void> leaveChannel() async {
    await engine.leaveChannel();
    isJoined = false;
    remoteUid = null;
    stopCallTimer();
    update();
  }

  @override
  void onClose() {
    _timer.cancel();
    engine.release();
    super.onClose();
  }
}
