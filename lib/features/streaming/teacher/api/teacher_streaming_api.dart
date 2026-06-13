import 'package:BBInaseem/api_connection/auth_connection.dart';
import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/features/streaming/teacher/provider/teacher_streaming_provider.dart';
import 'package:BBInaseem/provider/auth_provider.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:BBInaseem/static_files/my_url.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class TeacherStreamingAPI extends GetConnect {
  final Map? dataProvider = Get.put(TokenProvider()).userData;

  /// Create a new live stream
  Future<Map<String, dynamic>?> createStream(Map data) async {
    EasyLoading.show(status: "Creating stream...");
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await post(
        '${mainApi}teacher/streaming/create',
        data,
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
      } else if (response.body["error"] == false) {
        // Parse and store the created stream
        StreamModel stream = StreamModel.fromJson(response.body['results']);
        Get.put(TeacherStreamingProvider()).setCurrentStream(stream);
        EasyLoading.dismiss();
        return response.body;
      } else {
        EasyLoading.dismiss();
        Get.snackbar(
          "Error",
          response.body["message"] ?? "Failed to create stream",
          colorText: MyColor.white0,
          backgroundColor: MyColor.red,
        );
        return {"error": true};
      }
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
      return {"error": true};
    }
    return null;
  }

  /// Get current active stream
  Future<StreamModel?> getCurrentStream() async {
    EasyLoading.show(status: "Loading...");
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await get(
        '${mainApi}teacher/streaming/current',
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
      } else if (response.body["error"] == false) {
        Get.put(TeacherStreamingProvider()).changeLoading(false);

        if (response.body['results'] != null) {
          StreamModel stream = StreamModel.fromJson(response.body['results']);
          Get.put(TeacherStreamingProvider()).setCurrentStream(stream);
          EasyLoading.dismiss();
          return stream;
        } else {
          Get.put(TeacherStreamingProvider()).setCurrentStream(null);
          EasyLoading.dismiss();
          return null;
        }
      } else {
        EasyLoading.dismiss();
        Get.put(TeacherStreamingProvider()).changeLoading(false);
        return null;
      }
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
      return null;
    }
    return null;
  }

  /// Get stream history
  Future<void> getStreamHistory() async {
    EasyLoading.show(status: "Loading...");
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await get(
        '${mainApi}teacher/streaming/history',
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
      } else if (response.body["error"] == false) {
        Get.put(TeacherStreamingProvider()).changeLoading(false);

        List<StreamModel> streams = [];
        if (response.body['results'] != null &&
            response.body['results']['data'] != null) {
          for (var item in response.body['results']['data']) {
            streams.add(StreamModel.fromJson(item));
          }
        }

        Get.put(TeacherStreamingProvider()).setStreamHistory(streams);
        EasyLoading.dismiss();
      } else {
        EasyLoading.dismiss();
        Get.put(TeacherStreamingProvider()).changeLoading(false);
      }
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
    }
  }

  /// End active stream
  Future<bool> endStream(String streamId) async {
    EasyLoading.show(status: "Ending stream...");
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await put(
        '${mainApi}teacher/streaming/end',
        {"stream_id": streamId},
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
        return false;
      } else if (response.body["error"] == false) {
        Get.put(TeacherStreamingProvider()).clearCurrentStream();
        EasyLoading.showSuccess("Stream ended successfully");
        return true;
      } else {
        EasyLoading.dismiss();
        Get.snackbar(
          "Error",
          response.body["message"] ?? "Failed to end stream",
          colorText: MyColor.white0,
          backgroundColor: MyColor.red,
        );
        return false;
      }
    } catch (e) {
      EasyLoading.dismiss();
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
      return false;
    }
  }

  /// Get teacher's classes for streaming
  /// Uses the mainData endpoint to fetch account_division data
  Future<List<Map<String, dynamic>>> getTeacherClasses() async {
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      // Use the mainData endpoint to get teacher's classes
      final response = await get(
        '${mainApi}mainData',
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
        return [];
      } else if (!response.body["error"]) {
        if (response.body['results'] != null &&
            response.body['results']['account'] != null &&
            response.body['results']['account']['account_division'] != null) {
          List<Map<String, dynamic>> classes = [];
          for (var item in response.body['results']['account']
              ['account_division']) {
            classes.add({
              'id': item['_id'],
              'name': item['class_name'] ?? 'Class',
            });
          }
          return classes;
        }
        return [];
      } else {
        Get.snackbar(
          "Error",
          response.body["message"] ?? "Failed to load classes",
          colorText: MyColor.white0,
          backgroundColor: MyColor.red,
        );
        return [];
      }
    } catch (e) {
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
      return [];
    }
  }
}
