class SkillRequest {
  final int? id;
  final int? fromUserId;
  final int? toUserId;
  final String fromUser;
  final String toUser;
  final String offeredSkill;
  final String requestedSkill;
  final String status;
  final DateTime? createdAt;

  SkillRequest({
    this.id,
    this.fromUserId,
    this.toUserId,
    required this.fromUser,
    required this.toUser,
    required this.offeredSkill,
    required this.requestedSkill,
    this.status = 'pending',
    this.createdAt,
  });

  factory SkillRequest.fromJson(Map<String, dynamic> json) {
    return SkillRequest(
      id: json['id'] as int?,
      fromUserId: json['from_user_id'] as int?,
      toUserId: json['to_user_id'] as int?,
      fromUser: json['from_user_name'] ?? json['fromUser'] ?? '',
      toUser: json['to_user_name'] ?? json['toUser'] ?? '',
      offeredSkill: json['offered_skill'] ?? json['offeredSkill'] ?? '',
      requestedSkill: json['requested_skill'] ?? json['requestedSkill'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (toUserId != null) 'toUserId': toUserId,
      'offeredSkill': offeredSkill,
      'requestedSkill': requestedSkill,
      'status': status,
    };
  }
}
