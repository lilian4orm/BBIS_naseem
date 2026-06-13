class StreamModel {
  final String id;
  final String streamType;
  final bool isEnded;
  final String? endedAt;
  final String name;
  final String description;
  final String channelName;
  final String createdAt;
  final StreamHost host;
  final String? agoraToken;
  final int? agoraUid;

  StreamModel({
    required this.id,
    required this.streamType,
    required this.isEnded,
    this.endedAt,
    required this.name,
    required this.description,
    required this.channelName,
    required this.createdAt,
    required this.host,
    this.agoraToken,
    this.agoraUid,
  });

  factory StreamModel.fromJson(Map<String, dynamic> json) {
    return StreamModel(
      id: json['_id'] ?? '',
      streamType: json['stream_type'] ?? 'audio',
      isEnded: json['is_ended'] ?? false,
      endedAt: json['ended_at'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      channelName: json['channel_name'] ?? '',
      createdAt: json['createdAt'] ?? '',
      host: StreamHost.fromJson(json['host'] ?? {}),
      agoraToken: json['agora_token'],
      agoraUid: json['agora_uid'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'stream_type': streamType,
      'is_ended': isEnded,
      'ended_at': endedAt,
      'name': name,
      'description': description,
      'channel_name': channelName,
      'createdAt': createdAt,
      'host': host.toJson(),
      'agora_token': agoraToken,
      'agora_uid': agoraUid,
    };
  }
}

class StreamHost {
  final String id;
  final String accountName;
  final String accountType;

  StreamHost({
    required this.id,
    required this.accountName,
    required this.accountType,
  });

  factory StreamHost.fromJson(Map<String, dynamic> json) {
    return StreamHost(
      id: json['_id'] ?? '',
      accountName: json['account_name'] ?? '',
      accountType: json['account_type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'account_name': accountName,
      'account_type': accountType,
    };
  }
}
