class Submission {
  final String id;
  final String contestId;
  final String userId;
  final String mediaUrl;
  final String mediaType;
  final String? caption;
  final String status;
  final int likesCount;
  final DateTime createdAt;
  bool hasVoted;

  Submission({
    required this.id,
    required this.contestId,
    required this.userId,
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
    required this.status,
    this.likesCount = 0,
    required this.createdAt,
    this.hasVoted = false,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'] as String,
      contestId: json['contest_id'] as String,
      userId: json['user_id'] as String,
      mediaUrl: json['media_url'] as String,
      mediaType: json['media_type'] as String,
      caption: json['caption'] as String?,
      status: json['status'] as String,
      likesCount: json['likes_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      hasVoted: json['has_voted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contest_id': contestId,
      'user_id': userId,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'caption': caption,
      'status': status,
      'likes_count': likesCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Submission copyWith({
    String? id,
    String? contestId,
    String? userId,
    String? mediaUrl,
    String? mediaType,
    String? caption,
    String? status,
    int? likesCount,
    DateTime? createdAt,
    bool? hasVoted,
  }) {
    return Submission(
      id: id ?? this.id,
      contestId: contestId ?? this.contestId,
      userId: userId ?? this.userId,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      caption: caption ?? this.caption,
      status: status ?? this.status,
      likesCount: likesCount ?? this.likesCount,
      createdAt: createdAt ?? this.createdAt,
      hasVoted: hasVoted ?? this.hasVoted,
    );
  }
}
