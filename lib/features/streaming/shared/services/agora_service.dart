import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService extends GetxController {
  RtcEngine? _engine;
  bool _isInitialized = false;

  // Stream state
  bool isMuted = false;
  bool isVideoEnabled = true;
  bool isJoined = false;
  List<int> remoteUsers = [];

  RtcEngine? get engine => _engine;
  bool get isInitialized => _isInitialized;

  /// Initialize Agora engine
  Future<bool> initEngine(String appId) async {
    if (_isInitialized && _engine != null) {
      return true;
    }

    try {
      // Create RTC engine
      _engine = createAgoraRtcEngine();

      await _engine!.initialize(RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));

      // Set up event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            print('Successfully joined channel: ${connection.channelId}');
            isJoined = true;
            update();
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            print('Remote user joined: $remoteUid');
            remoteUsers.add(remoteUid);
            update();
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            print('Remote user left: $remoteUid');
            remoteUsers.remove(remoteUid);
            update();
          },
          onLeaveChannel: (RtcConnection connection, RtcStats stats) {
            print('Left channel');
            isJoined = false;
            remoteUsers.clear();
            update();
          },
          onError: (ErrorCodeType err, String msg) {
            print('Agora Error: $err - $msg');
          },
        ),
      );

      _isInitialized = true;
      return true;
    } catch (e) {
      print('Failed to initialize Agora: $e');
      return false;
    }
  }

  /// Request camera and microphone permissions
  Future<bool> requestPermissions({bool needCamera = true}) async {
    try {
      Map<Permission, PermissionStatus> statuses = {};

      if (needCamera) {
        statuses = await [
          Permission.camera,
          Permission.microphone,
        ].request();
      } else {
        statuses = await [
          Permission.microphone,
        ].request();
      }

      bool allGranted = true;
      statuses.forEach((permission, status) {
        if (!status.isGranted) {
          allGranted = false;
        }
      });

      return allGranted;
    } catch (e) {
      print('Error requesting permissions: $e');
      return false;
    }
  }

  /// Join channel as broadcaster (teacher)
  Future<bool> joinChannelAsBroadcaster({
    required String channelName,
    required String token,
    required int uid,
    bool enableVideo = true,
  }) async {
    if (!_isInitialized || _engine == null) {
      print('Agora engine not initialized');
      return false;
    }

    try {
      // Request permissions
      bool hasPermissions = await requestPermissions(needCamera: enableVideo);
      if (!hasPermissions) {
        Get.snackbar(
          'Permissions Required',
          'Please grant camera and microphone permissions to start streaming',
        );
        return false;
      }

      // Enable video if needed
      if (enableVideo) {
        await _engine!.enableVideo();
        await _engine!.startPreview();
        isVideoEnabled = true;
      } else {
        await _engine!.disableVideo();
        isVideoEnabled = false;
      }

      // Set client role as broadcaster
      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      // Join channel
      await _engine!.joinChannel(
        token: token,
        channelId: channelName,
        uid: uid,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );

      return true;
    } catch (e) {
      print('Failed to join channel as broadcaster: $e');
      return false;
    }
  }

  /// Join channel as audience (student)
  Future<bool> joinChannelAsAudience({
    required String channelName,
    required String token,
    required int uid,
  }) async {
    if (!_isInitialized || _engine == null) {
      print('Agora engine not initialized');
      return false;
    }

    try {
      // Request microphone permission (students might want to speak)
      bool hasPermissions = await requestPermissions(needCamera: false);
      if (!hasPermissions) {
        Get.snackbar(
          'Permission Required',
          'Please grant microphone permission to join the stream',
        );
        return false;
      }

      // Enable video to receive
      await _engine!.enableVideo();

      // Set client role as audience
      await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);

      // Join channel
      await _engine!.joinChannel(
        token: token,
        channelId: channelName,
        uid: uid,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: ClientRoleType.clientRoleAudience,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );

      return true;
    } catch (e) {
      print('Failed to join channel as audience: $e');
      return false;
    }
  }

  /// Leave channel
  Future<void> leaveChannel() async {
    if (_engine != null) {
      await _engine!.leaveChannel();
      isJoined = false;
      remoteUsers.clear();
      update();
    }
  }

  /// Toggle microphone mute
  Future<void> toggleMute() async {
    if (_engine != null) {
      isMuted = !isMuted;
      await _engine!.muteLocalAudioStream(isMuted);
      update();
    }
  }

  /// Toggle video
  Future<void> toggleVideo() async {
    if (_engine != null) {
      isVideoEnabled = !isVideoEnabled;
      await _engine!.muteLocalVideoStream(!isVideoEnabled);

      if (isVideoEnabled) {
        await _engine!.startPreview();
      } else {
        await _engine!.stopPreview();
      }

      update();
    }
  }

  /// Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_engine != null) {
      await _engine!.switchCamera();
    }
  }

  /// Dispose engine
  @override
  Future<void> dispose() async {
    if (_engine != null) {
      await _engine!.leaveChannel();
      await _engine!.release();
      _engine = null;
      _isInitialized = false;
      isJoined = false;
      remoteUsers.clear();
      isMuted = false;
      isVideoEnabled = true;
    }
    super.dispose();
  }
}
