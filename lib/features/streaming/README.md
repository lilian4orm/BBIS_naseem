# Live Streaming Feature

This folder contains the complete live streaming feature organized by domain (teacher/student).

## Structure

```
lib/features/streaming/
├── shared/                          # Shared code between teacher and student
│   ├── models/
│   │   └── streaming_model.dart     # Stream data models
│   ├── services/
│   │   └── agora_service.dart       # Agora RTC service
│   └── streaming_shared.dart        # Barrel file for shared exports
│
├── teacher/                         # Teacher-specific streaming code
│   ├── api/
│   │   └── teacher_streaming_api.dart    # API calls for teachers
│   ├── provider/
│   │   └── teacher_streaming_provider.dart # State management
│   ├── views/
│   │   ├── create_stream_screen.dart      # Create new stream
│   │   ├── current_stream_screen.dart     # View active stream
│   │   ├── stream_history_screen.dart     # View past streams
│   │   └── stream_room_screen.dart        # Broadcasting interface
│   └── teacher_streaming.dart       # Barrel file for teacher exports
│
├── student/                         # Student-specific streaming code
│   ├── api/
│   │   └── student_streaming_api.dart     # API calls for students
│   ├── provider/
│   │   └── student_streaming_provider.dart # State management
│   ├── views/
│   │   ├── active_streams_screen.dart     # Browse active streams
│   │   └── student_stream_room_screen.dart # Viewing interface
│   └── student_streaming.dart       # Barrel file for student exports
│
└── streaming_feature.dart           # Main barrel file for entire feature
```

## Features

### Teacher Features
- **Create Live Stream**: Start audio or video lessons
- **Select Classes**: Choose which classes can join
- **Stream Management**: View current active stream
- **Stream History**: View past streaming sessions
- **Broadcasting**: Full control over camera, microphone, and participants

### Student Features
- **Browse Streams**: View all active live lessons
- **Filter**: Filter by audio/video streams
- **Join Stream**: Join live lessons
- **Viewing**: Watch teacher's video/audio stream
- **Interactive**: Mute/unmute audio controls

## Usage

### Importing the Feature

```dart
// Import entire feature
import 'package:BBInaseem/features/streaming/streaming_feature.dart';

// Import specific parts
import 'package:BBInaseem/features/streaming/teacher/teacher_streaming.dart';
import 'package:BBInaseem/features/streaming/student/student_streaming.dart';
import 'package:BBInaseem/features/streaming/shared/streaming_shared.dart';
```

### Integration Points

**Teacher Home** (`lib/screens/teacher/teacher_home.dart`):
```dart
import 'package:BBInaseem/features/streaming/teacher/views/create_stream_screen.dart';

// Quick action button
QuickActionItem(
  title: "Live Lessons",
  onTap: () => Get.to(() => const CreateStreamScreen()),
)
```

**Student Dashboard** (`lib/screens/student/dashboard_student/dashboard.dart`):
```dart
import 'package:BBInaseem/features/streaming/student/views/active_streams_screen.dart';

// Grid item
_gridContainer(
  "Live Lessons",
  "assets/img/dashboard/email.png",
  const ActiveStreamsScreen(),
  true
)
```

## Dependencies

- `agora_rtc_engine`: ^6.3.2 - Real-time audio/video streaming
- `permission_handler`: ^11.0.0 - Camera/microphone permissions
- `get`: State management and navigation
- `flutter_easyloading`: Loading indicators

## Backend API Endpoints

### Teacher Endpoints
- `POST /teacher/streaming/create` - Create new stream
- `GET /teacher/streaming/current` - Get active stream
- `GET /teacher/streaming/history` - Get stream history
- `PUT /teacher/streaming/end` - End active stream
- `GET /mainData` - Get teacher's classes (from `results.account.account_division`)

### Student Endpoints
- `GET /student/streaming` - Get active streams (with pagination)
- `POST /student/streaming/join` - Join a stream
- `PUT /student/streaming/leave` - Leave a stream

## Configuration

**Agora App ID**: Configured in `lib/static_files/my_url.dart`
```dart
const String agoraAppId = "377c02d8352a4e16bb1e70665a79d4be";
```

## Notes

- Backend provides Agora tokens and UIDs for security
- Streams support both audio-only and video modes
- Teachers can select specific classes for each stream
- Students see only streams for their classes
- Real-time participant tracking
- Automatic cleanup on disconnect
- **Teacher classes are fetched from the mainData API** (`account.account_division`)
