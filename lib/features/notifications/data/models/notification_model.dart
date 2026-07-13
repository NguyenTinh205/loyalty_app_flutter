class NotificationModel {
  final int id;
  final int? memberId;
  final String title;
  final String body;
  final String type;
  final int? referenceId;
  final String? referenceType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    this.memberId,
    required this.title,
    required this.body,
    required this.type,
    this.referenceId,
    this.referenceType,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // API có thể trả id dạng string ("55") hoặc int (55)
    int parseInt(dynamic val) =>
        val is int ? val : int.tryParse(val?.toString() ?? '') ?? 0;
    int? parseIntNullable(dynamic val) =>
        val == null ? null : (val is int ? val : int.tryParse(val.toString()));

    return NotificationModel(
      id: parseInt(json['id']),
      memberId: parseIntNullable(json['member_id']),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? 'GENERAL',
      referenceId: parseIntNullable(json['reference_id']),
      referenceType: json['reference_type']?.toString(),
      isRead: json['is_read'] == true,
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      memberId: memberId,
      title: title,
      body: body,
      type: type,
      referenceId: referenceId,
      referenceType: referenceType,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}
