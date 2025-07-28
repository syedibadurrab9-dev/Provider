import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const String appId = "6b2fcafc7d9c4d88bf81a05637ecb8e9";
const String token =
    "007eJxTYLi3espu+WKzHU3S5yKWJfA+NmWffreibbJlKFtLDfOXYwsVGMySjNKSE9OSzVMsk01SLCyS0iwMEw1MzYzNU5OTLFIt2S5JpDcEMjJ07/vLzMgAgSA+C0NJanEJAwMAYC4gJA==";
const String channelName = "test"; // Ensure both caller and receiver use the same channel

class ReceivingCall extends StatefulWidget {
  const ReceivingCall({super.key});

  @override
  _ReceivingCallState createState() => _ReceivingCallState();
}

class _ReceivingCallState extends State<ReceivingCall> {
  late RtcEngine _engine;
  int _remoteUid = 0; // Remote user ID
  bool _isEngineReady = false; // Flag to ensure Agora engine is initialized

  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  Future<void> _initAgora() async {
    await [Permission.camera, Permission.microphone].request();

    // Create Agora engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(RtcEngineContext(appId: appId));

    // Set event handlers
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          setState(() {
            _remoteUid = remoteUid;
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          setState(() {
            _remoteUid = 0;
          });
        },
      ),
    );

    await _engine.enableVideo();

    // Set user role as broadcaster
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

    // Join channel
    await _engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: 0,
      options: ChannelMediaOptions(),
    );

    // Mark engine as ready
    setState(() {
      _isEngineReady = true;
    });
  }

  // Leave channel and cleanup
  void _leaveChannel() async {
    await _engine.leaveChannel();
    _engine.release();
  }

  @override
  void dispose() {
    _leaveChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Caller - Agora Video Call'),
      ),
      body: Stack(
        children: [
          // Only render video view when engine is ready
          _isEngineReady && _remoteUid != 0
              ? AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: _engine,
                    canvas: VideoCanvas(uid: _remoteUid),
                    connection: const RtcConnection(channelId: channelName),
                  ),
                )
              : Center(child: Text('Waiting for receiver to join...')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _leaveChannel,
        child: Icon(Icons.call_end),
      ),
    );
  }
}
