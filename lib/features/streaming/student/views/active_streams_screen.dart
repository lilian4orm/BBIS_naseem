import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/features/streaming/student/api/student_streaming_api.dart';
import 'package:BBInaseem/features/streaming/student/provider/student_streaming_provider.dart';
import 'package:BBInaseem/features/streaming/student/views/student_stream_room_screen.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ActiveStreamsScreen extends StatefulWidget {
  const ActiveStreamsScreen({super.key});

  @override
  State<ActiveStreamsScreen> createState() => _ActiveStreamsScreenState();
}

class _ActiveStreamsScreenState extends State<ActiveStreamsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadStreams();
    _scrollController.addListener(_onScroll);
  }

  void _loadStreams({bool refresh = false}) {
    final provider = Get.put(StudentStreamingProvider());
    if (refresh) {
      provider.clearStreams();
    }
    StudentStreamingAPI().getActiveStreams(
      page: refresh ? 1 : provider.currentPage,
      limit: 10,
      streamType: provider.currentStreamType,
      isEnded: false,
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = Get.put(StudentStreamingProvider());
      if (provider.hasMore && !provider.isLoading) {
        StudentStreamingAPI().getActiveStreams(
          page: provider.currentPage + 1,
          limit: 10,
          streamType: provider.currentStreamType,
          isEnded: false,
        );
      }
    }
  }

  Future<void> _joinStream(StreamModel stream) async {
    final result = await StudentStreamingAPI().joinStream(stream.id);
    if (result != null && result['error'] == false) {
      // Validate stream configuration before navigating
      final streamData = result['results'];
      if (streamData == null) {
        Get.snackbar(
          'Error',
          'Failed to join stream. Please try again.',
          backgroundColor: MyColor.red,
          colorText: MyColor.white0,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Check if required stream data is present
      if (streamData['agora_token'] == null ||
          streamData['agora_token'].toString().isEmpty) {
        Get.snackbar(
          'Configuration Error',
          'Stream configuration is incomplete. Please contact your teacher.',
          backgroundColor: MyColor.red,
          colorText: MyColor.white0,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      // Navigate to stream room
      Get.to(() => StudentStreamRoomScreen(
            streamData: streamData,
            streamInfo: stream,
          ));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Lessons'),
        backgroundColor: MyColor.purple,
        actions: [
          GetBuilder<StudentStreamingProvider>(
            init: StudentStreamingProvider(),
            builder: (provider) => PopupMenuButton<String>(
              onSelected: (value) {
                provider.setStreamType(value);
                _loadStreams(refresh: true);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'audio',
                  child: Row(
                    children: [
                      Icon(Icons.mic, size: 20),
                      SizedBox(width: 8),
                      Text('Audio Only'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'video',
                  child: Row(
                    children: [
                      Icon(Icons.videocam, size: 20),
                      SizedBox(width: 8),
                      Text('Video'),
                    ],
                  ),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(
                      provider.currentStreamType == 'video'
                          ? Icons.videocam
                          : Icons.mic,
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: GetBuilder<StudentStreamingProvider>(
        init: StudentStreamingProvider(),
        builder: (provider) {
          if (provider.isLoading && provider.activeStreams.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: MyColor.purple),
            );
          }

          if (provider.activeStreams.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.stream,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No active streams',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Check back later for live lessons',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _loadStreams(refresh: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyColor.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadStreams(refresh: true),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount:
                  provider.activeStreams.length + (provider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == provider.activeStreams.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(
                        color: MyColor.purple,
                      ),
                    ),
                  );
                }

                final stream = provider.activeStreams[index];
                return _buildStreamCard(stream);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStreamCard(StreamModel stream) {
    final createdAt = DateTime.tryParse(stream.createdAt);
    final timeAgo = createdAt != null ? _getTimeAgo(createdAt) : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _joinStream(stream),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Live indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Stream type icon
                  Icon(
                    stream.streamType == 'video' ? Icons.videocam : Icons.mic,
                    size: 18,
                    color: MyColor.purple,
                  ),
                  const Spacer(),
                  // Time ago
                  Text(
                    timeAgo,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Stream name
              Text(
                stream.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (stream.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  stream.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),

              // Host info
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: MyColor.purple,
                    child: Text(
                      stream.host.accountName.isNotEmpty
                          ? stream.host.accountName[0].toUpperCase()
                          : 'T',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stream.host.accountName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Teacher',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _joinStream(stream),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Join'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyColor.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return DateFormat('MMM dd').format(dateTime);
    }
  }
}
