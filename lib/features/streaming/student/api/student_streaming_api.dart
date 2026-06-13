import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';
import 'package:BBInaseem/provider/auth_provider.dart';
import 'package:BBInaseem/features/streaming/student/provider/student_streaming_provider.dart';
import 'package:BBInaseem/static_files/my_color.dart';
import 'package:BBInaseem/static_files/my_url.dart';
import 'package:BBInaseem/api_connection/auth_connection.dart';

class StudentStreamingAPI extends GetConnect {
  final Map? dataProvider = Get.put(TokenProvider()).userData;

  /// Get active streams for student
  Future<void> getActiveStreams({
    int page = 1,
    int limit = 10,
    String streamType = 'audio',
    bool isEnded = false,
  }) async {
    if (page == 1) {
      EasyLoading.show(status: "Loading...");
    }

    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await get(
        '${mainApi}student/streaming?page=$page&limit=$limit&streamType=$streamType&is_ended=$isEnded',
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
      } else if (response.body["error"] == false) {
        Get.put(StudentStreamingProvider()).changeLoading(false);

        List<StreamModel> streams = [];
        int totalCount = 0;

        if (response.body['results'] != null) {
          if (response.body['results']['data'] != null) {
            for (var item in response.body['results']['data']) {
              streams.add(StreamModel.fromJson(item));
            }
          }
          totalCount = response.body['results']['count'] ?? 0;
        }

        if (page == 1) {
          Get.put(StudentStreamingProvider()).setStreams(streams, totalCount);
        } else {
          Get.put(StudentStreamingProvider()).addStreams(streams);
        }

        EasyLoading.dismiss();
      } else {
        EasyLoading.dismiss();
        Get.put(StudentStreamingProvider()).changeLoading(false);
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

  /// Join a stream
  Future<Map<String, dynamic>?> joinStream(String streamId) async {
    EasyLoading.show(status: "Joining stream...");
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await post(
        '${mainApi}student/streaming/join',
        {"stream_id": streamId},
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
      } else if (response.body["error"] == false) {
        EasyLoading.dismiss();
        return response.body;
      } else {
        EasyLoading.dismiss();
        Get.snackbar(
          "Error",
          response.body["message"] ?? "Failed to join stream",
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

  /// Leave a stream
  Future<bool> leaveStream(String streamId) async {
    Map<String, String> headers = {"Authorization": dataProvider!['token']};

    try {
      final response = await put(
        '${mainApi}student/streaming/leave',
        {"stream_id": streamId},
        headers: headers,
      );

      if (response.statusCode == 401) {
        Auth().redirect();
        return false;
      } else if (response.body["error"] == false) {
        return true;
      } else {
        Get.snackbar(
          "Error",
          response.body["message"] ?? "Failed to leave stream",
          colorText: MyColor.white0,
          backgroundColor: MyColor.red,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        "error",
        'Error in connection',
        colorText: MyColor.white0,
        backgroundColor: MyColor.red,
      );
      return false;
    }
  }
}
