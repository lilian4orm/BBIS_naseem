import 'package:get/get.dart';

import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';

class StudentStreamingProvider extends GetxController {
  List<StreamModel> activeStreams = [];
  bool isLoading = true;
  int currentPage = 1;
  int totalCount = 0;
  String currentStreamType = 'audio';
  bool hasMore = true;

  void setStreams(List<StreamModel> streams, int total) {
    activeStreams = streams;
    totalCount = total;
    currentPage = 1;
    hasMore = streams.length < total;
    update();
  }

  void addStreams(List<StreamModel> streams) {
    activeStreams.addAll(streams);
    currentPage++;
    hasMore = activeStreams.length < totalCount;
    update();
  }

  void clearStreams() {
    activeStreams.clear();
    currentPage = 1;
    totalCount = 0;
    hasMore = true;
    update();
  }

  void changeLoading(bool loading) {
    isLoading = loading;
    update();
  }

  void setStreamType(String type) {
    currentStreamType = type;
    update();
  }

  bool get hasActiveStreams => activeStreams.isNotEmpty;
}
