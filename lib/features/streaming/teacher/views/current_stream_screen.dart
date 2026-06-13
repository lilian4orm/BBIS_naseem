import 'package:BBInaseem/features/streaming/teacher/api/teacher_streaming_api.dart';
import 'package:BBInaseem/features/streaming/teacher/provider/teacher_streaming_provider.dart';
import 'package:BBInaseem/features/streaming/teacher/views/stream_room_screen.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CurrentStreamScreen extends StatefulWidget {
  const CurrentStreamScreen({super.key});

  @override
  State<CurrentStreamScreen> createState() => _CurrentStreamScreenState();
}

class _CurrentStreamScreenState extends State<CurrentStreamScreen> {
  @override
  void initState() {
    super.initState();
    _loadCurrentStream();
  }

  Future<void> _loadCurrentStream() async {
    await TeacherStreamingAPI().getCurrentStream();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Stream'),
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

          if (provider.currentStream == null) {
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
                    'No active stream',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Create a new stream to get started',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          final stream = provider.currentStream!;
          final createdAt = DateTime.tryParse(stream.createdAt);
          final formattedDate = createdAt != null
              ? DateFormat('MMM dd, yyyy - hh:mm a').format(createdAt)
              : stream.createdAt;

          return RefreshIndicator(
            onRefresh: _loadCurrentStream,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stream info card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      stream.isEnded ? Colors.grey : Colors.red,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  stream.isEnded ? 'ENDED' : 'LIVE',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  stream.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (stream.description.isNotEmpty) ...[
                            Text(
                              stream.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const Divider(),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.videocam,
                            'Type',
                            stream.streamType == 'video'
                                ? 'Video'
                                : 'Audio Only',
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.access_time,
                            'Started',
                            formattedDate,
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.person,
                            'Host',
                            stream.host.accountName,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action buttons
                  if (!stream.isEnded) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.to(() => StreamRoomScreen(
                                streamData: stream.toJson(),
                                isHost: true,
                              ));
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text(
                          'Join Stream Room',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyColor.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _endStream(stream.id),
                        icon: const Icon(Icons.stop),
                        label: const Text(
                          'End Stream',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: MyColor.purple),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
