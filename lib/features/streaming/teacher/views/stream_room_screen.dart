import 'package:BBInaseem/features/streaming/teacher/api/teacher_streaming_api.dart';
import 'package:BBInaseem/features/streaming/shared/services/agora_service.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:BBInaseem/static_files/my_url.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StreamRoomScreen extends StatefulWidget {
  final Map<String, dynamic> streamData;
  final bool isHost;

  const StreamRoomScreen({
    super.key,
    required this.streamData,
    this.isHost = true,
  });

  @override
  State<StreamRoomScreen> createState() => _StreamRoomScreenState();
}

class _StreamRoomScreenState extends State<StreamRoomScreen> {
  final AgoraService _agoraService = Get.put(AgoraService());
  bool _isInitializing = true;
  String? _errorMessage;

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
      final String channelName = widget.streamData['channel_name'] ?? '';
      final int uid = widget.streamData['agora_uid'] ?? 0;
      final bool isVideo = widget.streamData['stream_type'] == 'video';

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

      // Join channel as broadcaster
      bool joined = await _agoraService.joinChannelAsBroadcaster(
        channelName: channelName,
        token: token,
        uid: uid,
        enableVideo: isVideo,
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

  Future<void> _endStream() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Stream'),
        content: const Text('Are you sure you want to end this live stream?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'End Stream',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final streamId = widget.streamData['_id'] ?? '';
      final success = await TeacherStreamingAPI().endStream(streamId);

      if (success) {
        await _agoraService.leaveChannel();
        Get.back();
      }
    }
  }

  @override
  void dispose() {
    _agoraService.leaveChannel();
    super.dispose();
  }

  Widget _buildVideoView() {
    return GetBuilder<AgoraService>(
      builder: (service) {
        if (service.engine == null) {
          return const Center(child: Text('Camera not available'));
        }

        return Stack(
          children: [
            // Local video (teacher)
            AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: service.engine!,
                canvas: const VideoCanvas(uid: 0),
              ),
            ),

            // Remote users grid
            if (service.remoteUsers.isNotEmpty)
              Positioned(
                top: 50,
                right: 10,
                child: SizedBox(
                  width: 120,
                  height: 160,
                  child: ListView.builder(
                    itemCount: service.remoteUsers.length,
                    itemBuilder: (context, index) {
                      final remoteUid = service.remoteUsers[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        width: 120,
                        height: 160,
                        child: AgoraVideoView(
                          controller: VideoViewController.remote(
                            rtcEngine: service.engine!,
                            canvas: VideoCanvas(uid: remoteUid),
                            connection: RtcConnection(
                              channelId: widget.streamData['channel_name'],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAudioView() {
    return GetBuilder<AgoraService>(
      builder: (service) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                service.isMuted ? Icons.mic_off : Icons.mic,
                size: 100,
                color: service.isMuted ? Colors.red : MyColor.purple,
              ),
              const SizedBox(height: 20),
              Text(
                service.isMuted ? 'Microphone Muted' : 'Broadcasting Audio',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text(
                '${service.remoteUsers.length} participants',
                style: const TextStyle(fontSize: 18),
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
                'Starting stream...',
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

    final isVideo = widget.streamData['stream_type'] == 'video';

    return Scaffold(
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
                      onPressed: _endStream,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.streamData['name'] ?? 'Live Stream',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GetBuilder<AgoraService>(
                            builder: (service) => Text(
                              '${service.remoteUsers.length} viewers',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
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

                      // Video toggle (only for video streams)
                      if (isVideo)
                        _buildControlButton(
                          icon: service.isVideoEnabled
                              ? Icons.videocam
                              : Icons.videocam_off,
                          label: service.isVideoEnabled
                              ? 'Stop Video'
                              : 'Start Video',
                          onPressed: service.toggleVideo,
                          color: service.isVideoEnabled
                              ? Colors.white
                              : Colors.red,
                        ),

                      // Switch camera (only for video streams)
                      if (isVideo)
                        _buildControlButton(
                          icon: Icons.switch_camera,
                          label: 'Switch',
                          onPressed: service.switchCamera,
                        ),

                      // End stream button
                      _buildControlButton(
                        icon: Icons.call_end,
                        label: 'End',
                        onPressed: _endStream,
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
