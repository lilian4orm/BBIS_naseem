import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/features/streaming/teacher/api/teacher_streaming_api.dart';
import 'package:BBInaseem/features/streaming/teacher/provider/teacher_streaming_provider.dart';
import 'package:BBInaseem/features/streaming/teacher/views/create_stream_screen.dart';
import 'package:BBInaseem/features/streaming/teacher/views/stream_room_screen.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TeacherStreamingMainScreen extends StatefulWidget {
  const TeacherStreamingMainScreen({super.key});

  @override
  State<TeacherStreamingMainScreen> createState() =>
      _TeacherStreamingMainScreenState();
}

class _TeacherStreamingMainScreenState
    extends State<TeacherStreamingMainScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      TeacherStreamingAPI().getCurrentStream(),
      TeacherStreamingAPI().getStreamHistory(),
    ]);
  }

  Future<void> _endStream(String streamId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Stream'),
        content: const Text(
          'Are you sure you want to end this live stream? All participants will be disconnected.',
        ),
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
      final success = await TeacherStreamingAPI().endStream(streamId);
      if (success) {
        setState(() {});
      }
    }
  }

  void _showStreamDetails(StreamModel stream) {
    final createdAt = DateTime.tryParse(stream.createdAt);
    final formattedDate = createdAt != null
        ? DateFormat('MMM dd, yyyy - hh:mm a').format(createdAt)
        : stream.createdAt;

    String? duration;
    if (stream.endedAt != null) {
      final endedAt = DateTime.tryParse(stream.endedAt!);
      if (createdAt != null && endedAt != null) {
        final diff = endedAt.difference(createdAt);
        final hours = diff.inHours;
        final minutes = diff.inMinutes.remainder(60);
        if (hours > 0) {
          duration = '${hours}h ${minutes}m';
        } else {
          duration = '${minutes}m';
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(stream.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stream.description.isNotEmpty) ...[
              Text(
                stream.description,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
            ],
            _buildDetailRow('Type', stream.streamType),
            const SizedBox(height: 8),
            _buildDetailRow('Started', formattedDate),
            if (duration != null) ...[
              const SizedBox(height: 8),
              _buildDetailRow('Duration', duration),
            ],
            const SizedBox(height: 8),
            _buildDetailRow('Host', stream.host.accountName),
            const SizedBox(height: 8),
            _buildDetailRow('Status', stream.isEnded ? 'Ended' : 'Live'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Lessons'),
        backgroundColor: MyColor.purple,
      ),
      body: GetBuilder<TeacherStreamingProvider>(
        init: TeacherStreamingProvider(),
        builder: (provider) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyColor.purple),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                // Current stream section (at top)
                if (provider.currentStream != null &&
                    !provider.currentStream!.isEnded)
                  SliverToBoxAdapter(
                    child: _buildCurrentStreamCard(provider.currentStream!),
                  ),

                // Stream history section
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              'History',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          );
                        }

                        if (provider.streamHistory.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.history,
                                    size: 60,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No stream history',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Your past streams will appear here',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final stream = provider.streamHistory[index - 1];
                        return _buildStreamHistoryCard(stream);
                      },
                      childCount: provider.streamHistory.isEmpty
                          ? 2
                          : provider.streamHistory.length + 1,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(() => const CreateStreamScreen());
        },
        backgroundColor: MyColor.purple,
        icon: const Icon(Icons.add),
        label: const Text('Create Stream'),
      ),
    );
  }

  Widget _buildCurrentStreamCard(StreamModel stream) {
    final createdAt = DateTime.tryParse(stream.createdAt);
    final formattedDate = createdAt != null
        ? DateFormat('MMM dd, yyyy - hh:mm a').format(createdAt)
        : stream.createdAt;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [MyColor.purple, MyColor.purple.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: MyColor.purple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: Colors.white,
                        size: 8,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'LIVE NOW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Icon(
                  stream.streamType == 'video' ? Icons.videocam : Icons.mic,
                  color: Colors.white,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              stream.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (stream.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                stream.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Text(
              formattedDate,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Validate stream configuration before joining
                      if (stream.agoraToken == null ||
                          stream.agoraToken!.isEmpty ||
                          stream.channelName.isEmpty) {
                        Get.snackbar(
                          'Invalid Stream',
                          'Stream configuration is invalid. Please try creating a new stream.',
                          colorText: MyColor.white0,
                          backgroundColor: MyColor.red,
                          duration: const Duration(seconds: 4),
                        );
                        return;
                      }

                      Get.to(() => StreamRoomScreen(
                            streamData: {
                              'id': stream.id,
                              'channel_name': stream.channelName,
                              'stream_type': stream.streamType,
                              'agora_token': stream.agoraToken!,
                              'agora_uid': stream.agoraUid ?? 0,
                            },
                          ));
                    },
                    icon: const Icon(Icons.login),
                    label: const Text('Join Stream Room'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: MyColor.purple,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _endStream(stream.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('End'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreamHistoryCard(StreamModel stream) {
    final createdAt = DateTime.tryParse(stream.createdAt);
    final formattedDate = createdAt != null
        ? DateFormat('MMM dd, yyyy').format(createdAt)
        : stream.createdAt;
    final formattedTime =
        createdAt != null ? DateFormat('hh:mm a').format(createdAt) : '';

    String? duration;
    if (stream.endedAt != null) {
      final endedAt = DateTime.tryParse(stream.endedAt!);
      if (createdAt != null && endedAt != null) {
        final diff = endedAt.difference(createdAt);
        final hours = diff.inHours;
        final minutes = diff.inMinutes.remainder(60);
        if (hours > 0) {
          duration = '${hours}h ${minutes}m';
        } else {
          duration = '${minutes}m';
        }
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showStreamDetails(stream),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: stream.streamType == 'video'
                          ? MyColor.purple.withOpacity(0.1)
                          : MyColor.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      stream.streamType == 'video' ? Icons.videocam : Icons.mic,
                      color: MyColor.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stream.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$formattedDate • $formattedTime',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (duration != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        duration,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              if (stream.description.isNotEmpty) ...[
                const SizedBox(height: 12),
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
            ],
          ),
        ),
      ),
    );
  }
}
