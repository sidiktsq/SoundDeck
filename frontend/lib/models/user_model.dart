class UserModel {
  final int id;
  final String name;
  final String email;
  final String? robloxUsername;
  final String? avatar;
  final UserStats? stats;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.robloxUsername,
    this.avatar,
    this.stats,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      robloxUsername: json['roblox_username'],
      avatar: json['avatar'],
      stats: json['stats'] != null ? UserStats.fromJson(json['stats']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'roblox_username': robloxUsername,
    'avatar': avatar,
  };
}

class UserStats {
  final int totalAudio;
  final int convertedCount;
  final int uploadedCount;
  final int favoritesCount;

  UserStats({
    required this.totalAudio,
    required this.convertedCount,
    required this.uploadedCount,
    required this.favoritesCount,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalAudio: json['total_audio'] ?? 0,
      convertedCount: json['converted_count'] ?? 0,
      uploadedCount: json['uploaded_count'] ?? 0,
      favoritesCount: json['favorites_count'] ?? 0,
    );
  }
}
