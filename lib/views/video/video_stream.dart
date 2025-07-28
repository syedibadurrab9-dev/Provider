// import 'dart:math'; // Import the math library for random number generation
// import 'package:flutter/material.dart';
// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// const String appId = "6b2fcafc7d9c4d88bf81a05637ecb8e9";
// const String initialToken =
//     "007eJxTYLi3espu+WKzHU3S5yKWJfA+NmWffreibbJlKFtLDfOXYwsVGMySjNKSE9OSzVMsk01SLCyS0iwMEw1MzYzNU5OTLFIt2S5JpDcEMjJ07/vLzMgAgSA+C0NJanEJAwMAYC4gJA==";
// const String channelName = "test"; // Replace with your actual channel name
//
// class VideoStreamScreen extends StatefulWidget {
//   @override
//   _VideoStreamScreenState createState() => _VideoStreamScreenState();
// }
//
// class _VideoStreamScreenState extends State<VideoStreamScreen> with WidgetsBindingObserver {
//   late RtcEngine _engine;
//   int? _remoteUid;
//   bool _isJoined = false;
//   String _currentToken = initialToken;
//   bool _isCameraOn = true;
//   bool _isMicOn = true;
//
//   // List of random icons
//   final List<IconData> _randomIcons = [
//     Icons.camera,
//     Icons.videocam_off,
//     Icons.face,
//     Icons.image,
//     Icons.videogame_asset,
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     checkPermissionsAndInitializeAgora();
//   }
//
//   Future<void> checkPermissionsAndInitializeAgora() async {
//     if (await Permission.camera.request().isGranted &&
//         await Permission.microphone.request().isGranted) {
//       print('Permissions granted');
//       _initAgora();
//     } else {
//       print('Permissions denied');
//     }
//   }
//
//   Future<void> renewTokenOnServer() async {
//     String newToken = await requestNewTokenFromServer();
//     await _engine.renewToken(newToken);
//     setState(() {
//       _currentToken = newToken;
//     });
//     print("Token renewed successfully");
//   }
//
//   Future<String> requestNewTokenFromServer() async {
//     await Future.delayed(const Duration(seconds: 2)); // Simulate server call delay
//     return "NEW_TEMP_TOKEN_FROM_SERVER";
//   }
//
//   Future<void> _initAgora() async {
//     _engine = createAgoraRtcEngine();
//     await _engine.initialize(const RtcEngineContext(appId: appId));
//
//     _engine.registerEventHandler(RtcEngineEventHandler(
//       onError: (ErrorCodeType code, String text) {
//         print('Agora Error: $code text $text');
//       },
//       onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
//         print('Remote user joined: $remoteUid');
//         setState(() {
//           _remoteUid = remoteUid;
//         });
//       },
//       onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
//         print('Remote user left: $remoteUid');
//         setState(() {
//           _remoteUid = null;
//         });
//       },
//       onTokenPrivilegeWillExpire: (RtcConnection connection, String reason) {
//         print("Token is about to expire. Requesting a new token...");
//         renewTokenOnServer();
//       },
//     ));
//
//     await _engine.enableVideo();
//     await _engine.enableAudio();
//     await _engine.startPreview();
//
//     await _engine.joinChannel(
//       token: initialToken,
//       channelId: channelName,
//       uid: 0, // Use a specific UID for the local user
//       options: const ChannelMediaOptions(
//         clientRoleType: ClientRoleType.clientRoleBroadcaster,
//       ),
//     );
//
//     setState(() {
//       _isJoined = true;
//     });
//   }
//
//   void _leaveChannel() async {
//     await _engine.leaveChannel();
//     setState(() {
//       _isJoined = false;
//       _remoteUid = null;
//     });
//   }
//
//   void _toggleCamera() async {
//     _isCameraOn = !_isCameraOn;
//     await _engine.enableLocalVideo(_isCameraOn);
//     setState(() {});
//   }
//
//   void _toggleMic() async {
//     _isMicOn = !_isMicOn;
//     await _engine.muteLocalAudioStream(!_isMicOn);
//     setState(() {});
//   }
//
//   void _switchCamera() async {
//     try {
//       await _engine.switchCamera();
//       setState(() {});
//     } catch (e) {
//       print("Error switching camera: $e");
//     }
//   }
//
//   Future<void> _showLeaveConfirmationDialog() async {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false, // User must tap button to dismiss
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('End Call'),
//           content: const Text('Are you sure you want to end the call?'),
//           actions: <Widget>[
//             TextButton(
//               child: const Text('No'),
//               onPressed: () {
//                 Navigator.of(context).pop(); // Dismiss the dialog
//               },
//             ),
//             TextButton(
//               child: const Text('Yes'),
//               onPressed: () {
//                 _leaveChannel();
//                 Navigator.of(context).pop(); // Dismiss the dialog
//                 Navigator.of(context).pop(); // Close the video stream screen
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _engine.release();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Gradient Background
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [Colors.black, Colors.grey.shade900],
//               ),
//             ),
//           ),
//           Column(
//             children: [
//               // Top (Remote Video View)
//               Expanded(
//                 child: Stack(
//                   children: [
//                     _remoteUid != null
//                         ? AgoraVideoView(
//                             controller: VideoViewController.remote(
//                               rtcEngine: _engine,
//                               canvas: VideoCanvas(uid: _remoteUid),
//                               connection: const RtcConnection(channelId: channelName),
//                             ),
//                           )
//                         : const Center(
//                             child: Text(
//                               'Waiting for remote user...',
//                               style: TextStyle(color: Colors.white),
//                             ),
//                           ),
//                   ],
//                 ),
//               ),
//               // Bottom (Local Video View)
//               Expanded(
//                 child: _isJoined
//                     ? (_isCameraOn
//                         ? AgoraVideoView(
//                             controller: VideoViewController(
//                               rtcEngine: _engine,
//                               canvas: const VideoCanvas(uid: 0), // Local video view
//                             ),
//                           )
//                         : Container(
//                             color: Colors.black, // Make the container black
//                             child: Center(
//                               child: Icon(
//                                 _randomIcons[Random().nextInt(_randomIcons.length)],
//                                 color: Colors.white,
//                                 size: 100,
//                               ),
//                             ),
//                           ))
//                     : const Center(child: CircularProgressIndicator()),
//               ),
//             ],
//           ),
//           // Bottom Icons
//           Positioned(
//             bottom: 20,
//             left: 0,
//             right: 0,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildGradientCircleButton(Icons.switch_camera, _switchCamera),
//                 _buildGradientCircleButton(
//                   _isCameraOn ? Icons.videocam : Icons.videocam_off,
//                   _toggleCamera,
//                 ),
//                 _buildGradientCircleButton(
//                   _isMicOn ? Icons.mic : Icons.mic_off,
//                   _toggleMic,
//                 ),
//                 _buildCircleButton(Icons.call_end,
//                     color: Colors.red, onPressed: _showLeaveConfirmationDialog),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildGradientCircleButton(IconData icon, VoidCallback onPressed) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         width: 60,
//         height: 60,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: LinearGradient(
//             colors: [Colors.blue, Colors.purple],
//           ),
//         ),
//         child: Icon(icon, color: Colors.white, size: 30),
//       ),
//     );
//   }
//
//   Widget _buildCircleButton(IconData icon, {VoidCallback? onPressed, Color color = Colors.white}) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         width: 60,
//         height: 60,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: Colors.black.withOpacity(0.5),
//         ),
//         child: Icon(icon, color: color, size: 30),
//       ),
//     );
//   }
// }
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/video_controller.dart';

class VideoStreamScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<VideoController>(
        init: VideoController(),
        builder: (controller) {
          return Stack(
            children: [
              // Gradient Background
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.grey.shade900],
                  ),
                ),
              ),
              Column(
                children: [
                  // Top (Remote Video View with Call Timer)
                  Expanded(
                    child: Stack(
                      children: [
                        controller.remoteUid != null
                            ? AgoraVideoView(
                                controller: VideoViewController.remote(
                                  rtcEngine: controller.engine,
                                  canvas: VideoCanvas(uid: controller.remoteUid),
                                  connection: const RtcConnection(channelId: channelName),
                                ),
                              )
                            : const Center(
                                child: Text(
                                  'Waiting for remote user...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                        // Call Timer
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            color: Colors.black,
                            child: Text(
                              _formatDuration(controller.callDuration),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bottom (Local Video View with Message Placeholder)
                  Expanded(
                    child: Stack(
                      children: [
                        controller.isJoined
                            ? (controller.isCameraOn
                                ? AgoraVideoView(
                                    controller: VideoViewController(
                                      rtcEngine: controller.engine,
                                      canvas: const VideoCanvas(uid: 0),
                                    ),
                                  )
                                : Container(
                                    color: Colors.black,
                                    child: Center(
                                      child: Icon(
                                        Icons.videocam_off,
                                        color: Colors.white,
                                        size: 100,
                                      ),
                                    ),
                                  ))
                            : const Center(child: CircularProgressIndicator()),
                        // Message Placeholder
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            color: Colors.black,
                            child: const Text(
                              'Message Placeholder',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Bottom Icons
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildGradientCircleButton(Icons.switch_camera, controller.switchCamera),
                    _buildGradientCircleButton(
                      controller.isCameraOn ? Icons.videocam : Icons.videocam_off,
                      controller.toggleCamera,
                    ),
                    _buildGradientCircleButton(
                      controller.isMicOn ? Icons.mic : Icons.mic_off,
                      controller.toggleMic,
                    ),
                    _buildCircleButton(
                      Icons.call_end,
                      color: Colors.red,
                      onPressed: controller.leaveChannel,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGradientCircleButton(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, {VoidCallback? onPressed, Color color = Colors.white}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.5),
        ),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return [hours, minutes, seconds].join(':');
  }
}
