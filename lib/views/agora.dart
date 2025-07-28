import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async'; // For handling timers

const String appId = "6b2fcafc7d9c4d88bf81a05637ecb8e9";
const String initialToken =
    "007eJxTYOApWiPkt2elzFLmnYfvKLJy/TiqqJt85tHHgoatXxLPzXuuwGCWZJSWnJiWbJ5imWySYmGRlGZhmGhgamZsnpqcZJFqedNFML0hkJHh7KtIZkYGCATx2RlKUotLMvPSGRgAEbsivg==";
const String channelName = "testing";

class VideoCallPage extends StatefulWidget {
  @override
  _VideoCallPageState createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  late RtcEngine _engine;
  String _currentToken = initialToken;
  int _remoteUid = 0;
  Timer? _tokenRefreshTimer;

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  Future<void> initAgora() async {
    // await handlePermissions();

    // Initialize Agora engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(RtcEngineContext(appId: appId));

    await _engine.enableVideo();
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

    _engine.registerEventHandler(RtcEngineEventHandler(
      onUserJoined: (RtcConnection connection, int uid, dynamic elapsed) {
        print("Local user $uid joined the channel $connection");
      },
      onUserOffline: (RtcConnection connection, int uid, UserOfflineReasonType reason) {
        print("Remote user $uid left the channel");
        setState(() {
          _remoteUid = 0;
        });
      },
      onTokenPrivilegeWillExpire: (RtcConnection connection, String reason) {
        print("Token is about to expire. Requesting a new token...");
        renewTokenOnServer();
      },
    ));

    await _engine.joinChannel(
        token: _currentToken, channelId: channelName, uid: 0, options: ChannelMediaOptions());

    // Start a timer to renew the token periodically
    _startTokenRefreshTimer();
  }

  // Simulate a backend request to get a new token
  Future<String> requestNewTokenFromServer() async {
    // Replace with your logic to get a new token from the server
    print("Requesting new token from server...");
    await Future.delayed(Duration(seconds: 2)); // Simulate server call delay
    return "NEW_TEMP_TOKEN_FROM_SERVER";
  }

  Future<void> renewTokenOnServer() async {
    String newToken = await requestNewTokenFromServer();

    // Renew token with Agora
    await _engine.renewToken(newToken);

    // Update the current token
    setState(() {
      _currentToken = newToken;
    });

    print("Token renewed successfully");
  }

  void _startTokenRefreshTimer() {
    // Assume your token expires after 1 hour (3600 seconds).
    // Refresh the token every 58 minutes (3480 seconds).
    _tokenRefreshTimer = Timer.periodic(Duration(seconds: 3480), (timer) async {
      print("Token refresh timer triggered. Renewing token...");
      await renewTokenOnServer();
    });
  }

  Future<void> leaveChannel() async {
    await _engine.leaveChannel();
    _tokenRefreshTimer?.cancel();
  }

  @override
  void dispose() {
    leaveChannel();
    _engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Agora Token Renewal Example"),
      ),
      body: Center(
        child: Text(_remoteUid != 0
            ? "Remote user $_remoteUid is connected"
            : "Waiting for a remote user..."),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: leaveChannel,
        child: Icon(Icons.call_end),
      ),
    );
  }
}
