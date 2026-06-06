class Skill {
  final int? id;
  final int? userId;
  final String name;
  final String description;
  final String userName;
  final String experience;
  final String exchange;

  Skill({
    this.id,
    this.userId,
    required this.name,
    required this.description,
    required this.userName,
    required this.experience,
    required this.exchange,
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      userName: json['user_name'] ?? json['userName'] ?? '',
      experience: json['experience'] ?? '',
      exchange: json['exchange'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'name': name,
      'description': description,
      'user_name': userName,
      'experience': experience,
      'exchange': exchange,
    };
  }

  Skill copyWith({
    int? id,
    int? userId,
    String? name,
    String? description,
    String? userName,
    String? experience,
    String? exchange,
  }) {
    return Skill(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      userName: userName ?? this.userName,
      experience: experience ?? this.experience,
      exchange: exchange ?? this.exchange,
    );
  }
}
