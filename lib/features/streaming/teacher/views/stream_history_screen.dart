import 'package:BBInaseem/features/streaming/teacher/api/teacher_streaming_api.dart';
import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/features/streaming/teacher/provider/teacher_streaming_provider.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class StreamHistoryScreen extends StatefulWidget {
  const StreamHistoryScreen({super.key});

  @override
  State<StreamHistoryScreen> createState() => _StreamHistoryScreenState();
}

class _StreamHistoryScreenState extends State<StreamHistoryScreen> {
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    await TeacherStreamingAPI().getStreamHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stream History'),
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

          if (provider.streamHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No stream history',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your past streams will appear here',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadHistory,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.streamHistory.length,
              itemBuilder: (context, index) {
                final stream = provider.streamHistory[index];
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
                      color: stream.streamType == 'video'
                          ? MyColor.purple
                          : MyColor.purple,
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
                          formattedDate,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (stream.isEnded)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Ended',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    formattedTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (duration != null) ...[
                    const SizedBox(width: 16),
                    Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      duration,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStreamDetails(StreamModel stream) {
    final createdAt = DateTime.tryParse(stream.createdAt);
    final formattedDate = createdAt != null
        ? DateFormat('MMM dd, yyyy - hh:mm a').format(createdAt)
        : stream.createdAt;

    String? endedAtFormatted;
    if (stream.endedAt != null) {
      final endedAt = DateTime.tryParse(stream.endedAt!);
      endedAtFormatted = endedAt != null
          ? DateFormat('MMM dd, yyyy - hh:mm a').format(endedAt)
          : stream.endedAt;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(stream.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (stream.description.isNotEmpty) ...[
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(stream.description),
                const SizedBox(height: 16),
              ],
              _buildDetailRow('Type',
                  stream.streamType == 'video' ? 'Video' : 'Audio Only'),
              const SizedBox(height: 8),
              _buildDetailRow('Started', formattedDate),
              if (endedAtFormatted != null) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Ended', endedAtFormatted),
              ],
              const SizedBox(height: 8),
              _buildDetailRow('Host', stream.host.accountName),
              const SizedBox(height: 8),
              _buildDetailRow('Status', stream.isEnded ? 'Ended' : 'Active'),
            ],
          ),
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
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}
