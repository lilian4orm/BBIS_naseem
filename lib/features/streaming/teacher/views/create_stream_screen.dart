import 'package:BBInaseem/features/streaming/teacher/api/teacher_streaming_api.dart';
import 'package:BBInaseem/features/streaming/teacher/views/current_stream_screen.dart';
import 'package:BBInaseem/features/streaming/teacher/views/stream_history_screen.dart';
import 'package:BBInaseem/features/streaming/teacher/views/stream_room_screen.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

class CreateStreamScreen extends StatefulWidget {
  const CreateStreamScreen({super.key});

  @override
  State<CreateStreamScreen> createState() => _CreateStreamScreenState();
}

class _CreateStreamScreenState extends State<CreateStreamScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final RoundedLoadingButtonController _btnController =
      RoundedLoadingButtonController();

  String _streamType = 'audio';
  final List<String> _selectedClasses = [];
  List<Map<String, dynamic>> _availableClasses = [];
  bool _isLoadingClasses = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoadingClasses = true;
    });

    final classes = await TeacherStreamingAPI().getTeacherClasses();

    setState(() {
      _availableClasses = classes;
      _isLoadingClasses = false;
    });
  }

  void _createStream() async {
    if (_nameController.text.trim().isEmpty) {
      _btnController.error();
      Get.snackbar(
        'Error',
        'Please enter stream name',
        backgroundColor: MyColor.red,
        colorText: MyColor.white0,
      );
      Future.delayed(const Duration(seconds: 2), () {
        _btnController.reset();
      });
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _btnController.error();
      Get.snackbar(
        'Error',
        'Please enter stream description',
        backgroundColor: MyColor.red,
        colorText: MyColor.white0,
      );
      Future.delayed(const Duration(seconds: 2), () {
        _btnController.reset();
      });
      return;
    }

    if (_selectedClasses.isEmpty) {
      _btnController.error();
      Get.snackbar(
        'Error',
        'Please select at least one class',
        backgroundColor: MyColor.red,
        colorText: MyColor.white0,
      );
      Future.delayed(const Duration(seconds: 2), () {
        _btnController.reset();
      });
      return;
    }

    final data = {
      'streamType': _streamType,
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'class_school_ids': _selectedClasses,
    };

    final result = await TeacherStreamingAPI().createStream(data);

    if (result != null && result['error'] == false) {
      // Validate stream configuration before navigating
      final streamData = result['results'];
      if (streamData == null) {
        _btnController.error();
        Get.snackbar(
          'Error',
          'Failed to create stream. Please try again.',
          backgroundColor: MyColor.red,
          colorText: MyColor.white0,
          duration: const Duration(seconds: 3),
        );
        Future.delayed(const Duration(seconds: 2), () {
          _btnController.reset();
        });
        return;
      }

      // Check if required stream data is present
      if (streamData['agora_token'] == null ||
          streamData['agora_token'].toString().isEmpty ||
          streamData['channel_name'] == null ||
          streamData['channel_name'].toString().isEmpty) {
        _btnController.error();
        Get.snackbar(
          'Configuration Error',
          'Stream was created but configuration is incomplete. Please contact support.',
          backgroundColor: MyColor.red,
          colorText: MyColor.white0,
          duration: const Duration(seconds: 4),
        );
        Future.delayed(const Duration(seconds: 2), () {
          _btnController.reset();
          Get.back(); // Go back to main screen
        });
        return;
      }

      _btnController.success();
      Future.delayed(const Duration(seconds: 1), () {
        Get.off(() => StreamRoomScreen(
              streamData: streamData,
              isHost: true,
            ));
      });
    } else {
      _btnController.error();
      Future.delayed(const Duration(seconds: 2), () {
        _btnController.reset();
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Live Stream'),
        backgroundColor: MyColor.purple,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Stream History',
            onPressed: () => Get.to(() => const StreamHistoryScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.live_tv),
            tooltip: 'Current Stream',
            onPressed: () => Get.to(() => const CurrentStreamScreen()),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stream Name
            const Text(
              'Stream Name',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Enter stream name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 20),

            // Description
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter stream description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 20),

            // Stream Type
            const Text(
              'Stream Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Audio Only'),
                    value: 'audio',
                    groupValue: _streamType,
                    onChanged: (value) {
                      setState(() {
                        _streamType = value!;
                      });
                    },
                    activeColor: MyColor.purple,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Video'),
                    value: 'video',
                    groupValue: _streamType,
                    onChanged: (value) {
                      setState(() {
                        _streamType = value!;
                      });
                    },
                    activeColor: MyColor.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Class Selection
            const Text(
              'Select Classes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _isLoadingClasses
                  ? const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: MyColor.purple,
                        ),
                      ),
                    )
                  : _availableClasses.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No classes available'),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _availableClasses.length,
                          itemBuilder: (context, index) {
                            final classItem = _availableClasses[index];
                            final isSelected =
                                _selectedClasses.contains(classItem['id']);

                            return CheckboxListTile(
                              title: Text(classItem['name']),
                              value: isSelected,
                              activeColor: MyColor.purple,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedClasses.add(classItem['id']);
                                  } else {
                                    _selectedClasses.remove(classItem['id']);
                                  }
                                });
                              },
                            );
                          },
                        ),
            ),
            const SizedBox(height: 30),

            // Create Button
            RoundedLoadingButton(
              controller: _btnController,
              onPressed: _createStream,
              color: MyColor.purple,
              successColor: MyColor.green,
              errorColor: MyColor.red,
              child: const Text(
                'Start Live Stream',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
