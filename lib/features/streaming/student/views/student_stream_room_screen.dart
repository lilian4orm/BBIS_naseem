import 'package:BBInaseem/features/streaming/student/api/student_streaming_api.dart';
import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/features/streaming/shared/services/agora_service.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:BBInaseem/static_files/my_url.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentStreamRoomScreen extends StatefulWidget {
  final Map<String, dynamic> streamData;
  final StreamModel streamInfo;

  const StudentStreamRoomScreen({
    super.key,
    required this.streamData,
    required this.streamInfo,
  });

  @override
  State<StudentStreamRoomScreen> createState() =>
      _StudentStreamRoomScreenState();
}

class _StudentStreamRoomScreenState extends State<StudentStreamRoomScreen> {
  final AgoraService _agoraService = Get.put(AgoraService());
  bool _isInitializing = true;
  String? _errorMessage;
  bool _hasLeft = false;

  @override
  void initState() {
    super.initState();
    _initializeAgora();
  }

  Future<void> _initializeAgora() async {
    try {
      // Extract data from stream response
      final String appId = widget.streamData['agora_app_id'] ?? agoraAppId;
      final String token = widget.streamData['agora_token'] ?? '';
      final String channelName = widget.streamInfo.channelName;
      final int uid = widget.streamData['agora_uid'] ?? 0;

      if (appId.isEmpty || token.isEmpty || channelName.isEmpty) {
        setState(() {
          _errorMessage = 'Invalid stream configuration';
          _isInitializing = false;
        });
        return;
      }

      // Initialize Agora engine
      bool initialized = await _agoraService.initEngine(appId);
      if (!initialized) {
        setState(() {
          _errorMessage = 'Failed to initialize streaming';
          _isInitializing = false;
        });
        return;
      }

      // Join channel as audience
      bool joined = await _agoraService.joinChannelAsAudience(
        channelName: channelName,
        token: token,
        uid: uid,
      );

      setState(() {
        _isInitializing = false;
        if (!joined) {
          _errorMessage = 'Failed to join stream';
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isInitializing = false;
      });
    }
  }

  Future<void> _leaveStream() async {
    if (_hasLeft) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Stream'),
        content: const Text('Are you sure you want to leave this live stream?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _hasLeft = true;
      await StudentStreamingAPI().leaveStream(widget.streamInfo.id);
      await _agoraService.leaveChannel();
      Get.back();
    }
  }

  @override
  void dispose() {
    if (!_hasLeft) {
      StudentStreamingAPI().leaveStream(widget.streamInfo.id);
      _agoraService.leaveChannel();
    }
    super.dispose();
  }

  Widget _buildVideoView() {
    return GetBuilder<AgoraService>(
      builder: (service) {
        if (service.engine == null) {
          return const Center(
            child: Text(
              'Waiting for video...',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          );
        }

        if (service.remoteUsers.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam_off,
                  size: 80,
                  color: Colors.white54,
                ),
                SizedBox(height: 20),
                Text(
                  'Waiting for teacher to start video...',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
          );
        }

        // Display the first remote user (teacher)
        final teacherUid = service.remoteUsers.first;
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: service.engine!,
            canvas: VideoCanvas(uid: teacherUid),
            connection: RtcConnection(
              channelId: widget.streamInfo.channelName,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAudioView() {
    return GetBuilder<AgoraService>(
      builder: (service) {
        final isTeacherConnected = service.remoteUsers.isNotEmpty;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isTeacherConnected ? Icons.mic : Icons.mic_off,
                size: 100,
                color: isTeacherConnected ? MyColor.purple : Colors.white54,
              ),
              const SizedBox(height: 20),
              Text(
                isTeacherConnected
                    ? 'Audio Stream Active'
                    : 'Waiting for teacher...',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.streamInfo.host.accountName,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: MyColor.purple),
              SizedBox(height: 20),
              Text(
                'Joining stream...',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final isVideo = widget.streamInfo.streamType == 'video';

    return WillPopScope(
      onWillPop: () async {
        await _leaveStream();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Video or Audio View
            isVideo ? _buildVideoView() : _buildAudioView(),

            // Top bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: _leaveStream,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.streamInfo.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.streamInfo.host.accountName,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: GetBuilder<AgoraService>(
                    builder: (service) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Mute button
                        _buildControlButton(
                          icon: service.isMuted ? Icons.mic_off : Icons.mic,
                          label: service.isMuted ? 'Unmute' : 'Mute',
                          onPressed: service.toggleMute,
                          color: service.isMuted ? Colors.red : Colors.white,
                        ),

                        // Leave button
                        _buildControlButton(
                          icon: Icons.call_end,
                          label: 'Leave',
                          onPressed: _leaveStream,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color color = Colors.white,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: Colors.white.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }
}
