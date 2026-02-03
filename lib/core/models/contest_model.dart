class Contest {
  final String id;
  final String title;
  final String description;
  final String contestType;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final int maxSubmissions;
  final String? createdBy;
  final DateTime createdAt;

  Contest({
    required this.id,
    required this.title,
    required this.description,
    required this.contestType,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.maxSubmissions = 1,
    this.createdBy,
    required this.createdAt,
  });

  factory Contest.fromJson(Map<String, dynamic> json) {
    return Contest(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      contestType: json['contest_type'] as String,
      status: json['status'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      maxSubmissions: json['max_submissions'] as int? ?? 1,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'contest_type': contestType,
      'status': status,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'max_submissions': maxSubmissions,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isActive {
    final now = DateTime.now();
    return status == 'active' && 
           now.isAfter(startDate) && 
           now.isBefore(endDate);
  }

  bool get isUpcoming {
    return status == 'draft' || DateTime.now().isBefore(startDate);
  }

  bool get isEnded {
    return status == 'ended' || DateTime.now().isAfter(endDate);
  }
}
