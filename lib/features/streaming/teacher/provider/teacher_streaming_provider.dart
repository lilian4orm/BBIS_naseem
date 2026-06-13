import 'package:get/get.dart';

import 'package:BBInaseem/features/streaming/shared/models/streaming_model.dart';

class TeacherStreamingProvider extends GetxController {
  StreamModel? currentStream;
  List<StreamModel> streamHistory = [];
  bool isLoading = true;

  void setCurrentStream(StreamModel? stream) {
    currentStream = stream;
    update();
  }

  void clearCurrentStream() {
    currentStream = null;
    update();
  }

  void setStreamHistory(List<StreamModel> streams) {
    streamHistory = streams;
    update();
  }

  void addToHistory(StreamModel stream) {
    streamHistory.insert(0, stream);
    update();
  }

  void changeLoading(bool loading) {
    isLoading = loading;
    update();
  }

  bool get hasActiveStream => currentStream != null && !currentStream!.isEnded;
}
